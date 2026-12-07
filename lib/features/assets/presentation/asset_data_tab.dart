import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';
import 'package:sga_bojanini/features/assets/application/assets_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_labels.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_management_actions.dart';
import 'package:sga_bojanini/features/assets/presentation/change_status_dialog.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_labels.dart';
import 'package:sga_bojanini/features/assets/presentation/technical_profile_section.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Datos generales del activo y sus acciones.
class AssetDataTab extends ConsumerWidget {
  const AssetDataTab({required this.asset, super.key});

  final Asset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final next = asset.nextMaintenance;
    final pending = asset.pendingTransfer;
    // Un traslado pendiente bloquea otro (409) y un activo dado de baja ya no
    // se traslada.
    // Mantiene vivo el controlador mientras el servidor responde.
    ref.watch(changeStatusControllerProvider);
    final canChangeStatus =
        ref.watch(permissionServiceProvider).can('activos.editar') &&
        !asset.isRetired;
    final canViewMaintenance = ref
        .watch(permissionServiceProvider)
        .can('activos_mantenimientos.ver');
    final canRequestTransfer =
        ref
            .watch(permissionServiceProvider)
            .can('activos_traslados.solicitar') &&
        pending == null &&
        !asset.isRetired;
    return RefreshIndicator(
      onRefresh: () => ref.refresh(assetDetailProvider(asset.id).future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(asset.name, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AssetStatusChip(status: asset.status),
          if (pending != null) ...[
            const SizedBox(height: AppSpacing.md),
            AlertBanner(
              message: l10n.assetPendingTransfer(pending.typeLabel ?? ''),
              kind: StatusKind.warning,
              icon: Icons.swap_horiz,
            ),
          ],
          if (next != null && next.isOverdue) ...[
            const SizedBox(height: AppSpacing.md),
            AlertBanner(
              message: l10n.assetMaintenanceOverdueOn(
                AppFormat.date(next.scheduledDate ?? ''),
              ),
              kind: StatusKind.error,
              icon: Icons.build_outlined,
              actionLabel: canViewMaintenance
                  ? l10n.assetViewMaintenance
                  : null,
              onAction: canViewMaintenance
                  ? () => context.push('/maintenance/${next.id}')
                  : null,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          InfoRow(label: l10n.assetCode, value: asset.code, mono: true),
          InfoRow(
            label: l10n.assetType,
            value: assetTypeLabel(l10n, asset.assetType),
          ),
          InfoRow(label: l10n.assetCategory, value: asset.category?.name),
          if (asset.isOffPremises)
            InfoRow(label: l10n.siteField, value: asset.site?.name),
          InfoRow(label: l10n.assetLocation, value: asset.locationLabel),
          InfoRow(label: l10n.assetResponsible, value: asset.responsible?.name),
          InfoRow(label: l10n.assetBrand, value: asset.brand),
          InfoRow(label: l10n.assetModel, value: asset.model),
          InfoRow(label: l10n.assetSerial, value: asset.serial, mono: true),
          InfoRow(label: l10n.assetSupplier, value: asset.supplier?.name),
          InfoRow(label: l10n.assetInvoice, value: asset.invoiceNumber),
          InfoRow(
            label: l10n.assetAcquisition,
            value: asset.acquisitionDate == null
                ? null
                : AppFormat.date(asset.acquisitionDate!),
          ),
          InfoRow(
            label: l10n.assetAcquisitionValue,
            value: asset.acquisitionValue == null
                ? null
                : AppFormat.cop(asset.acquisitionValue!),
          ),
          InfoRow(
            label: l10n.assetWarrantyUntil,
            value: asset.warrantyUntil == null
                ? null
                : AppFormat.date(asset.warrantyUntil!),
          ),
          if (asset.requiresMaintenance)
            InfoRow(
              label: l10n.assetNextMaintenance,
              value: next == null
                  ? l10n.assetNextMaintenanceNone
                  : [
                      maintenanceTypeLabel(
                        l10n,
                        MaintenanceType.parse(next.type),
                      ),
                      if (next.scheduledDate != null)
                        AppFormat.date(next.scheduledDate!),
                    ].join(' — '),
            ),
          InfoRow(label: l10n.assetDescription, value: asset.description),
          InfoRow(label: l10n.orderNotes, value: asset.notes),
          if (asset.isRetired) ...[
            InfoRow(
              label: l10n.assetRetiredAt,
              value: asset.retiredAt == null
                  ? null
                  : AppFormat.date(asset.retiredAt!),
            ),
            InfoRow(
              label: l10n.assetRetirementReason,
              value: asset.retirementReason,
            ),
          ],
          TechnicalProfileSection(profile: asset.technicalProfile),
          const SizedBox(height: AppSpacing.lg),
          if (canRequestTransfer) ...[
            BojaniButton(
              label: l10n.transferRequestAction,
              icon: Icons.swap_horiz,
              onPressed: () => context.push('/assets/${asset.id}/transfer'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (canChangeStatus) ...[
            BojaniButton(
              label: l10n.assetChangeStatus,
              icon: Icons.published_with_changes,
              kind: BojaniButtonKind.secondary,
              onPressed: () => unawaited(_changeStatus(context, ref)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AssetManagementActions(asset: asset),
          BojaniButton(
            label: l10n.assetLifeSheet,
            icon: Icons.picture_as_pdf_outlined,
            kind: BojaniButtonKind.secondary,
            onPressed: () => context.push('/assets/${asset.id}/life-sheet'),
          ),
          const SizedBox(height: AppSpacing.sm),
          BojaniButton(
            label: l10n.assetLabelAction,
            icon: Icons.qr_code_2,
            kind: BojaniButtonKind.secondary,
            onPressed: () => context.push('/assets/${asset.id}/label'),
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final filters = await ref.read(assetFiltersProvider.future);
    if (!context.mounted) return;
    final options = [
      for (final option in filters.settableStatuses)
        if (AssetStatus.parse(option.value) != asset.status &&
            AssetStatus.parse(option.value) != AssetStatus.unknown)
          AssetStatus.parse(option.value),
    ];
    final choice = await askNewStatus(context, options: options);
    if (choice == null || !context.mounted) return;
    final done = await ref
        .read(changeStatusControllerProvider.notifier)
        .change(asset.id, choice.status, reason: choice.reason);
    if (!context.mounted) return;
    if (done) {
      AppSnackbar.show(context, l10n.assetStatusChanged);
      return;
    }
    showWriteError(
      context,
      ref,
      error: ref.read(changeStatusControllerProvider).error,
      timeoutWarning: l10n.assetStatusTimeoutWarning,
    );
  }
}
