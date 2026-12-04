import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/features/admin/presentation/permission_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Roles de un usuario, como casillas.
class RoleChecklist extends StatelessWidget {
  const RoleChecklist({
    required this.roles,
    required this.selected,
    required this.onChanged,
    super.key,
    this.requireOne = false,
  });

  final List<Role> roles;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;
  final bool requireOne;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormField<void>(
      validator: (_) =>
          requireOne && selected.isEmpty ? l10n.userRoleRequired : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.userRoles, style: theme.textTheme.titleSmall),
          for (final role in roles)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(roleLabel(role.name)),
              value: selected.contains(role.id),
              onChanged: (checked) => onChanged(
                checked ?? false
                    ? {...selected, role.id}
                    : selected.difference({role.id}),
              ),
            ),
          if (field.errorText case final error?)
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
        ],
      ),
    );
  }
}
