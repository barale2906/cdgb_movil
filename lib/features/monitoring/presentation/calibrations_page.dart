import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/file_sharer.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/confirm_dialog.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_actions.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_repository.dart';
import 'package:sga_bojanini/features/monitoring/presentation/monitoring_labels.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Certificados de calibración de un sensor (descarga para compartir).
class CalibrationsPage extends ConsumerWidget {
  const CalibrationsPage({required this.sensorId, super.key});

  final int sensorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final certificates = ref.watch(calibrationsProvider(sensorId));
    final canEdit = ref.watch(
      permissionServiceProvider.select((p) => p.can('sensores.editar')),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.calibrationsTitle)),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () =>
                  context.push(SensorPaths.newCalibration(sensorId)),
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(l10n.calibrationUpload),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: certificates.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(calibrationsProvider(sensorId)),
                ),
                data: (items) => items.isEmpty
                    ? EmptyState(
                        icon: Icons.verified_outlined,
                        message: l10n.calibrationsEmpty,
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.refresh(calibrationsProvider(sensorId).future),
                        child: ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.md,
                            canEdit ? AppSpacing.fabClearance : AppSpacing.md,
                          ),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) => _CertificateTile(
                            sensorId: sensorId,
                            certificate: items[index],
                          ),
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

class _CertificateTile extends ConsumerWidget {
  const _CertificateTile({required this.sensorId, required this.certificate});

  final int sensorId;

  final CalibrationCertificate certificate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final canRemove = ref.watch(
      permissionServiceProvider.select((p) => p.can('sensores.editar')),
    );
    final busy = ref.watch(sensorActionsProvider).isSubmitting;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              certificate.certificateNumber ??
                  certificate.originalName ??
                  l10n.notAvailable,
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            // El estado va debajo: junto al número no cabe con texto grande.
            if (certificate.isCurrent)
              CalibrationChip(
                status: certificate.status,
                daysLeft: certificate.daysLeft,
              )
            else
              StatusChip(
                label: l10n.calibrationReplaced,
                kind: StatusKind.special,
              ),
            const SizedBox(height: AppSpacing.xs),
            if (certificate.laboratory != null) Text(certificate.laboratory!),
            if (certificate.expiresAt != null)
              Text(
                l10n.batchExpires(AppFormat.date(certificate.expiresAt!)),
                style: textTheme.bodySmall,
              ),
            if (certificate.calibratedAt != null)
              Text(
                l10n.calibrationDoneAt(
                  AppFormat.date(certificate.calibratedAt!),
                ),
                style: textTheme.bodySmall,
              ),
            if (certificate.uploadedBy?.name case final name?)
              Text(
                l10n.calibrationUploadedBy(name),
                style: textTheme.bodySmall,
              ),
            if (certificate.notes case final notes?) Text(notes),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                TextButton.icon(
                  onPressed: () => unawaited(_download(context, ref)),
                  icon: const Icon(Icons.download_outlined),
                  label: Text(l10n.calibrationDownload),
                ),
                if (canRemove)
                  TextButton.icon(
                    onPressed: busy
                        ? null
                        : () => unawaited(_remove(context, ref)),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.calibrationRemove),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.calibrationRemove,
      message: certificate.isCurrent
          ? l10n.calibrationRemoveCurrent
          : l10n.calibrationRemoveHistory,
      confirmLabel: l10n.calibrationRemove,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final done = await ref
        .read(sensorActionsProvider.notifier)
        .deleteCalibration(sensorId, certificate.id);
    if (!context.mounted) return;
    if (done) {
      AppSnackbar.show(context, l10n.calibrationRemoved);
    } else {
      showWriteError(
        context,
        ref,
        error: ref.read(sensorActionsProvider).error,
        timeoutWarning: l10n.calibrationTimeout,
      );
    }
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await ref
          .read(monitoringRepositoryProvider)
          .downloadCalibration(certificate.id);
      await ref.read(fileSharerProvider)(
        bytes,
        certificate.originalName ?? 'certificado-${certificate.id}.pdf',
      );
    } on Object {
      if (context.mounted) {
        AppSnackbar.show(
          context,
          l10n.errorGeneric,
          kind: AppSnackbarKind.error,
          closeLabel: l10n.actionClose,
        );
      }
    }
  }
}
