import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/config/app_environment.dart';
import 'package:sga_bojanini/core/config/app_environment_provider.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/api_error_message.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_actions.dart';
import 'package:sga_bojanini/features/monitoring/presentation/calibration_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Carga de un certificado de calibración; el anterior pasa al historial.
class CalibrationUploadPage extends ConsumerStatefulWidget {
  const CalibrationUploadPage({required this.sensorId, super.key});

  final int sensorId;

  @override
  ConsumerState<CalibrationUploadPage> createState() =>
      _CalibrationUploadPageState();
}

class _CalibrationUploadPageState extends ConsumerState<CalibrationUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final _input = CalibrationInput();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    final done = await ref
        .read(sensorActionsProvider.notifier)
        .uploadCalibration(widget.sensorId, _input.draft!);
    if (!done || !mounted) return;
    AppSnackbar.show(context, l10n.calibrationUploaded);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(sensorActionsProvider);
    final isProd = ref.watch(appEnvironmentProvider).env == AppEnv.prod;
    final canWrite = ref.watch(canWriteProvider);
    final error = submission.error;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.calibrationUploadTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CalibrationFields(
                        input: _input,
                        errors: error is ValidationException ? error : null,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        AlertBanner(
                          message: ApiErrorMessage.ofWrite(
                            l10n,
                            error,
                            isProd: isProd,
                            timeoutWarning: l10n.calibrationTimeout,
                          ),
                          kind: StatusKind.error,
                          icon: Icons.error_outline,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      BojaniButton(
                        label: l10n.calibrationUpload,
                        isLoading: submission.isSubmitting,
                        onPressed: canWrite ? () => unawaited(_upload()) : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
