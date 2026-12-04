import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_actions.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

enum _SensorOption { edit, users, deactivate }

/// Acciones de gestión del equipo (editar, usuarios con acceso y desactivar),
/// según permisos.
class SensorMenu extends ConsumerWidget {
  const SensorMenu({required this.sensor, super.key});

  final Sensor sensor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(sensorActionsProvider).isSubmitting;
    final canEdit = permissions.canAll(editSensorPermissions);
    final canAssign = permissions.canAll(sensorUsersPermissions);
    final canDeactivate =
        sensor.isActive && permissions.can('sensores.eliminar');
    if (!canEdit && !canAssign && !canDeactivate) {
      return const SizedBox.shrink();
    }
    return PopupMenuButton<_SensorOption>(
      enabled: !busy,
      onSelected: (option) => switch (option) {
        _SensorOption.edit => unawaited(
          context.push(SensorPaths.edit(sensor.id)),
        ),
        _SensorOption.users => unawaited(
          context.push(SensorPaths.users(sensor.id)),
        ),
        _SensorOption.deactivate => unawaited(_deactivate(context, ref)),
      },
      itemBuilder: (_) => [
        if (canEdit)
          PopupMenuItem(
            value: _SensorOption.edit,
            child: Text(l10n.sensorEdit),
          ),
        if (canAssign)
          PopupMenuItem(
            value: _SensorOption.users,
            child: Text(l10n.sensorUsers),
          ),
        if (canDeactivate)
          PopupMenuItem(
            value: _SensorOption.deactivate,
            child: Text(l10n.sensorDeactivate),
          ),
      ],
    );
  }

  Future<void> _deactivate(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.sensorDeactivate,
      message: l10n.sensorDeactivateConfirm(sensor.name),
      confirmLabel: l10n.sensorDeactivate,
      write: () =>
          ref.read(sensorActionsProvider.notifier).deactivate(sensor.id),
      error: () => ref.read(sensorActionsProvider).error,
      done: l10n.sensorDeactivated,
      timeoutWarning: l10n.sensorTimeout,
    );
  }
}
