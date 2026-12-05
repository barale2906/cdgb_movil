import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/widgets/check_list.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Almacenes, opcionales, de un usuario que se está creando.
class WarehouseChecklist extends StatelessWidget {
  const WarehouseChecklist({
    required this.warehouses,
    required this.selected,
    required this.onChanged,
    super.key,
    this.hasFullAccess = false,
  });

  final List<NamedRef> warehouses;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  /// Con acceso total el servidor asigna todos: no hay nada que elegir.
  final bool hasFullAccess;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.userNewWarehouses, style: theme.textTheme.titleSmall),
        if (hasFullAccess)
          Text(l10n.userAllWarehouses)
        else if (warehouses.isEmpty)
          Text(l10n.userAssignmentEmpty)
        else ...[
          Text(l10n.userNewWarehousesHelp),
          CheckList(
            items: [
              for (final item in warehouses)
                (id: item.id, title: item.name, subtitle: item.code),
            ],
            selected: selected,
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}
