import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/my_signature.dart';
import 'package:sga_bojanini/core/auth/session_controller.dart';
import 'package:sga_bojanini/core/config/app_environment.dart';
import 'package:sga_bojanini/core/config/app_environment_provider.dart';
import 'package:sga_bojanini/core/router/redirect.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/signoff_form.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/inventory/application/document_actions.dart';
import 'package:sga_bojanini/features/inventory/application/pending_providers.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/features/inventory/presentation/history_tab.dart';
import 'package:sga_bojanini/features/inventory/presentation/inventory_labels.dart';
import 'package:sga_bojanini/features/inventory/presentation/movement_form_shell.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Quien recibe revisa lo entregado y firma desde su usuario.
class ReceptionSignPage extends ConsumerStatefulWidget {
  const ReceptionSignPage({required this.documentId, super.key});

  final int documentId;

  @override
  ConsumerState<ReceptionSignPage> createState() => _ReceptionSignPageState();
}

class _ReceptionSignPageState extends ConsumerState<ReceptionSignPage> {
  final _signature = OwnSignatureController();

  @override
  void initState() {
    super.initState();
    _signature.suggestName(ref.read(currentUserProvider)?.name ?? '');
  }

  @override
  void dispose() {
    _signature.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool hasRegisteredSignature}) async {
    final l10n = AppLocalizations.of(context);
    final collected = await _signature.collect(
      hasRegisteredSignature: hasRegisteredSignature,
    );
    if (collected == null || !mounted) return;
    final done = await ref
        .read(signReceptionControllerProvider.notifier)
        .sign(widget.documentId, receivedBy: collected.signer);
    if (!done || !mounted) return;
    AppSnackbar.show(context, l10n.receptionSigned);
    context.canPop() ? context.pop() : context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final document = ref.watch(receptionDocumentProvider(widget.documentId));
    final hasSignature = ref.watch(mySignatureProvider).value != null;
    final submission = ref.watch(signReceptionControllerProvider);
    final isProd = ref.watch(appEnvironmentProvider).env == AppEnv.prod;
    final canWrite = ref.watch(canWriteProvider);
    final error = submission.error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.receptionTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: document.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(
                    receptionDocumentProvider(widget.documentId),
                  ),
                ),
                data: (data) => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ..._summary(context, data),
                      const SizedBox(height: AppSpacing.lg),
                      OwnSignatureForm(controller: _signature),
                      if (error != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        AlertBanner(
                          message: writeErrorMessage(
                            l10n,
                            error,
                            isProd: isProd,
                          ),
                          kind: StatusKind.error,
                          icon: Icons.error_outline,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: BojaniButton(
                label: l10n.receptionSignAction,
                isLoading: submission.isSubmitting,
                onPressed: canWrite && (document.value?.isPending ?? false)
                    ? () => unawaited(
                        _submit(hasRegisteredSignature: hasSignature),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _summary(BuildContext context, MovementDocument document) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return [
      Text(document.documentNumber, style: textTheme.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      InfoRow(
        label: l10n.documentType,
        value: movementTypeLabel(l10n, document.documentType),
      ),
      InfoRow(label: l10n.documentWarehouse, value: document.warehouseName),
      InfoRow(label: l10n.documentDestination, value: document.warehouseToName),
      InfoRow(
        label: l10n.signatureDelivered,
        value: document.deliverySignature?.signerName ?? document.userName,
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(l10n.documentLines, style: textTheme.titleSmall),
      const SizedBox(height: AppSpacing.sm),
      for (final line in document.movements)
        Card(child: MovementLineTile(line: line, card: false)),
    ];
  }
}
