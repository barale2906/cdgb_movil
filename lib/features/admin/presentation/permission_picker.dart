import 'package:flutter/material.dart';
import 'package:sga_bojanini/features/admin/data/role_admin_repository.dart';
import 'package:sga_bojanini/features/admin/presentation/permission_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Permisos agrupados por módulo; la casilla del módulo marca o quita todos.
class PermissionPicker extends StatelessWidget {
  const PermissionPicker({
    required this.groups,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final PermissionGroups groups;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.rolePermissions(selected.length),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final entry in groups.entries)
          _Module(
            title: moduleLabel(l10n, entry.key),
            permissions: entry.value,
            selected: selected,
            onChanged: onChanged,
          ),
      ],
    );
  }
}

class _Module extends StatelessWidget {
  const _Module({
    required this.title,
    required this.permissions,
    required this.selected,
    required this.onChanged,
  });

  final String title;
  final List<SystemPermission> permissions;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ids = {for (final permission in permissions) permission.id};
    final count = ids.intersection(selected).length;
    final all = count == ids.length;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      shape: const Border(),
      leading: Semantics(
        label: l10n.roleModuleAll(title),
        child: Checkbox(
          tristate: true,
          value: all
              ? true
              : count == 0
              ? false
              : null,
          onChanged: (_) =>
              onChanged(all ? selected.difference(ids) : selected.union(ids)),
        ),
      ),
      title: Text(title),
      subtitle: Text(l10n.roleModuleCount(count, ids.length)),
      children: [
        for (final permission in permissions)
          CheckboxListTile(
            title: Text(actionLabel(l10n, permission)),
            value: selected.contains(permission.id),
            onChanged: (checked) => onChanged(
              checked ?? false
                  ? {...selected, permission.id}
                  : selected.difference({permission.id}),
            ),
          ),
      ],
    );
  }
}
