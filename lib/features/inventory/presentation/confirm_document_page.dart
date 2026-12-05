import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/my_signature.dart';
import 'package:sga_bojanini/core/config/app_environment.dart';
import 'package:sga_bojanini/core/config/app_environment_provider.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/signoff_form.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/inventory/application/document_actions.dart';
import 'package:sga_bojanini/features/inventory/application/inventory_providers.dart';
import 'package:sga_bojanini/features/inventory/data/receiver_option.dart';
import 'package:sga_bojanini/features/inventory/presentation/movement_form_shell.dart';
import 'package:sga_bojanini/features/inventory/presentation/receiver_picker.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Confirma un comprobante: quien entrega (firma registrada o en pantalla)
/// y quien recibe (PIN de 3 dígitos o persona externa con firma).
class ConfirmDocumentPage extends ConsumerStatefulWidget {
  const ConfirmDocumentPage({required this.documentId, super.key});

  final int documentId;

  @override
  ConsumerState<ConfirmDocumentPage> createState() =>
      _ConfirmDocumentPageState();
}

class _ConfirmDocumentPageState extends ConsumerState<ConfirmDocumentPage> {
  final _signoff = SignoffController();
  ReceiverOption? _receiver;
  bool _receiverMissing = false;

  @override
  void dispose() {
    _signoff.dispose();
    super.dispose();
  }

  Future<void> _submit({
    required bool hasRegisteredSignature,
    required bool deliveryStored,
  }) async {
    if (_signoff.isDeferred) {
      return _leavePending(
        hasRegisteredSignature: hasRegisteredSignature,
        deliveryStored: deliveryStored,
      );
    }
    final l10n = AppLocalizations.of(context);
    final request = await _signoff.collect(
      hasRegisteredSignature: hasRegisteredSignature,
      deliveryStored: deliveryStored,
    );
    if (request == null) return;
    final document = await ref
        .read(confirmDocumentControllerProvider.notifier)
        .confirm(widget.documentId, request);
    if (document == null || !mounted) return;
    AppSnackbar.show(context, l10n.confirmedMessage);
    context.pop();
  }

  /// Firma solo la entrega y deja asignada la recepción.
  Future<void> _leavePending({
    required bool hasRegisteredSignature,
    required bool deliveryStored,
  }) async {
    final l10n = AppLocalizations.of(context);
    final delivery = await _signoff.collectDelivery(
      hasRegisteredSignature: hasRegisteredSignature,
      deliveryStored: deliveryStored,
    );
    if (!mounted) return;
    final receiver = _receiver;
    setState(() => _receiverMissing = receiver == null);
    if (delivery == null || receiver == null) return;
    final done = await ref
        .read(confirmDocumentControllerProvider.notifier)
        .signDelivery(
          widget.documentId,
          receiverId: receiver.id,
          deliveredBy: delivery.deliveredBy,
        );
    if (!done || !mounted) return;
    AppSnackbar.show(context, l10n.confirmLeftPending(receiver.name));
    context.pop();
  }

  Future<void> _chooseReceiver() async {
    final receiver = await pickReceiver(context);
    if (receiver == null || !mounted) return;
    setState(() {
      _receiver = receiver;
      _receiverMissing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasSignature = ref.watch(mySignatureProvider).value != null;
    final submission = ref.watch(confirmDocumentControllerProvider);
    final isProd = ref.watch(appEnvironmentProvider).env == AppEnv.prod;
    final canWrite = ref.watch(canWriteProvider);
    final deliverySigner = ref
        .watch(documentDetailProvider(widget.documentId))
        .value
        ?.deliverySignature
        ?.signerName;
    final error = submission.error;
    final pinError = error is ValidationException
        ? error.firstErrorFor('received_by.pin')
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.confirmTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SignoffForm(
                      controller: _signoff,
                      pinError: pinError,
                      deliveredSignerName: deliverySigner,
                      deferred: _DeferredReceiver(
                        receiver: _receiver,
                        missing: _receiverMissing,
                        onChoose: () => unawaited(_chooseReceiver()),
                      ),
                    ),
                    if (error != null && pinError == null) ...[
                      const SizedBox(height: AppSpacing.md),
                      AlertBanner(
                        message: writeErrorMessage(l10n, error, isProd: isProd),
                        kind: StatusKind.error,
                        icon: Icons.error_outline,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListenableBuilder(
                listenable: _signoff,
                builder: (context, _) => BojaniButton(
                  label: _signoff.isDeferred
                      ? l10n.confirmLeavePendingAction
                      : l10n.confirmAction,
                  isLoading: submission.isSubmitting,
                  onPressed: canWrite
                      ? () => unawaited(
                          _submit(
                            hasRegisteredSignature: hasSignature,
                            deliveryStored: deliverySigner != null,
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeferredReceiver extends StatelessWidget {
  const _DeferredReceiver({
    required this.receiver,
    required this.missing,
    required this.onChoose,
  });

  final ReceiverOption? receiver;
  final bool missing;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (receiver case final chosen?)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(l10n.confirmChosenReceiver(chosen.name)),
          ),
        BojaniButton(
          label: receiver == null
              ? l10n.confirmChooseReceiver
              : l10n.confirmChangeReceiver,
          icon: Icons.person_search_outlined,
          kind: BojaniButtonKind.secondary,
          onPressed: onChoose,
        ),
        if (missing) ...[
          const SizedBox(height: AppSpacing.sm),
          AlertBanner(
            message: l10n.confirmReceiverRequired,
            kind: StatusKind.error,
            icon: Icons.error_outline,
          ),
        ],
      ],
    );
  }
}
