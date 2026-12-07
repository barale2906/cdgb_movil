import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_actions_flow.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Botones de la orden. La acción principal es la siguiente del ciclo:
/// iniciar si está programada; registrar la ejecución si ya está en curso.
class MaintenanceDetailActions extends ConsumerWidget {
  const MaintenanceDetailActions({required this.item, super.key});

  final AssetMaintenance item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final can = MaintenanceAbilities(
      ref.watch(permissionServiceProvider),
      item,
    );
    final busy = ref.watch(maintenanceActionsProvider).isSubmitting;
    void open(String screen) =>
        unawaited(context.push('/maintenance/${item.id}/$screen'));
    Widget button(
      String label,
      IconData icon,
      VoidCallback? onPressed, {
      BojaniButtonKind kind = BojaniButtonKind.secondary,
      bool isLoading = false,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BojaniButton(
        label: label,
        icon: icon,
        kind: kind,
        isLoading: isLoading,
        onPressed: onPressed,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (can.start)
          button(
            l10n.maintenanceStart,
            Icons.play_arrow,
            () => unawaited(startMaintenance(context, ref, item)),
            kind: BojaniButtonKind.primary,
            isLoading: busy,
          ),
        if (can.complete)
          button(
            l10n.maintenanceComplete,
            Icons.task_alt,
            busy ? null : () => open('complete'),
            kind: can.start
                ? BojaniButtonKind.secondary
                : BojaniButtonKind.primary,
          ),
        if (can.reschedule)
          button(
            l10n.maintenanceRescheduleAction,
            Icons.event_repeat_outlined,
            busy ? null : () => open('reschedule'),
          ),
        button(
          l10n.maintenanceReport,
          Icons.picture_as_pdf_outlined,
          () => open('report'),
        ),
        if (can.cancel)
          button(
            l10n.maintenanceCancel,
            Icons.delete_outline,
            busy
                ? null
                : () => unawaited(cancelMaintenance(context, ref, item)),
            kind: BojaniButtonKind.tertiary,
          ),
      ],
    );
  }
}
