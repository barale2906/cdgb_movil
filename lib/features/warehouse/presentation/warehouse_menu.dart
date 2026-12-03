import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

enum _WarehouseOption { edit, users, delete }

/// Editar, ver usuarios y eliminar el almacén, según permisos.
class WarehouseMenu extends ConsumerWidget {
  const WarehouseMenu({
    required this.warehouseId,
    required this.name,
    required this.hasStock,
    super.key,
  });

  final int warehouseId;
  final String name;

  /// La capacidad muestra existencias: se advierte antes de eliminar.
  final bool hasStock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(warehouseActionsProvider).isSubmitting;
    final options = {
      if (permissions.canAll(editWarehousePermissions))
        _WarehouseOption.edit: l10n.warehouseEdit,
      if (permissions.can('almacenes.asignar'))
        _WarehouseOption.users: l10n.warehouseUsersTitle,
      if (permissions.can('almacenes.eliminar'))
        _WarehouseOption.delete: l10n.warehouseDelete,
    };
    if (options.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<_WarehouseOption>(
      enabled: !busy,
      onSelected: (option) => unawaited(switch (option) {
        _WarehouseOption.edit => context.push(
          WarehousePaths.edit(warehouseId),
        ),
        _WarehouseOption.users => context.push(
          WarehousePaths.users(warehouseId),
        ),
        _WarehouseOption.delete => _delete(context, ref),
      }),
      itemBuilder: (_) => [
        for (final entry in options.entries)
          PopupMenuItem(value: entry.key, child: Text(entry.value)),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final deleted = await confirmAndWrite(
      context,
      ref,
      title: l10n.warehouseDelete,
      message: [
        l10n.warehouseDeleteConfirm(name),
        if (hasStock) l10n.deleteHasStock,
        l10n.deleteNotChecked,
      ].join(' '),
      confirmLabel: l10n.warehouseDelete,
      write: () => ref
          .read(warehouseActionsProvider.notifier)
          .deleteWarehouse(warehouseId),
      error: () => ref.read(warehouseActionsProvider).error,
      done: l10n.warehouseDeleted,
      timeoutWarning: l10n.warehouseTimeout,
    );
    if (deleted && router.canPop()) router.pop();
  }
}
