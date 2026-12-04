import 'package:flutter/material.dart';

/// Elemento de un [CheckList].
typedef CheckItem = ({int id, String title, String? subtitle});

/// Casillas para elegir varios elementos de un conjunto.
class CheckList extends StatelessWidget {
  const CheckList({
    required this.items,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<CheckItem> items;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in items)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.title),
            subtitle: item.subtitle == null ? null : Text(item.subtitle!),
            value: selected.contains(item.id),
            onChanged: (checked) => onChanged(
              checked ?? false
                  ? {...selected, item.id}
                  : selected.difference({item.id}),
            ),
          ),
      ],
    );
  }
}
