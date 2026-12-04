import 'dart:async';

import 'package:flutter/material.dart';

/// Una acción de un [ActionMenu].
typedef MenuAction = ({String label, FutureOr<Object?> Function() run});

/// Menú de acciones de un elemento («⋮»). Sin acciones no se muestra, así que
/// basta con pasar solo las que el usuario puede ejecutar.
class ActionMenu extends StatelessWidget {
  const ActionMenu({
    required this.tooltip,
    required this.actions,
    super.key,
    this.enabled = true,
  });

  final String tooltip;
  final List<MenuAction> actions;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<MenuAction>(
      tooltip: tooltip,
      enabled: enabled,
      onSelected: (action) {
        final result = action.run();
        if (result is Future) unawaited(result);
      },
      itemBuilder: (_) => [
        for (final action in actions)
          PopupMenuItem(value: action, child: Text(action.label)),
      ],
    );
  }
}
