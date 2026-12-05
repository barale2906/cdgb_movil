import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Elementos aún sin guardar de un formulario: se agregan, se tocan para
/// editarlos y se quitan.
class DraftList extends StatelessWidget {
  const DraftList({
    required this.title,
    required this.emptyMessage,
    required this.addLabel,
    required this.items,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
    super.key,
  });

  final String title;
  final String emptyMessage;
  final String addLabel;
  final List<DraftItem> items;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        if (items.isEmpty) Text(emptyMessage),
        for (final (index, item) in items.indexed)
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              minTileHeight: AppSizes.minTouchTarget,
              title: Text(item.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.subtitle),
                  if (item.error != null)
                    Text(
                      item.error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
              ),
              onTap: () => onEdit(index),
              trailing: IconButton(
                tooltip: l10n.draftRemove(item.title),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => onRemove(index),
              ),
            ),
          ),
        BojaniButton(
          label: addLabel,
          icon: Icons.add,
          kind: BojaniButtonKind.secondary,
          onPressed: onAdd,
        ),
      ],
    );
  }
}

/// Resumen de un elemento de un [DraftList].
@immutable
class DraftItem {
  const DraftItem({required this.title, required this.subtitle, this.error});

  final String title;
  final String subtitle;
  final String? error;
}
