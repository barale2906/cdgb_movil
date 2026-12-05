import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/theme/app_theme.dart';
import 'package:sga_bojanini/core/widgets/choice_filter_bar.dart';

import '../../helpers/pump_app.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final theme = AppTheme.light();
  final unselectedBackground = theme.chipTheme.backgroundColor!;
  final selectedBackground = theme.colorScheme.secondaryContainer;

  Color labelColor(WidgetTester tester, String label) => tester
      .widget<RichText>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      )
      .text
      .style!
      .color!;

  testWidgets('el texto de los filtros cumple contraste AA', (tester) async {
    await tester.pumpApp(
      Material(
        child: ChoiceFilterBar<int>(
          options: const {0: 'Todos', 1: 'Vencidos'},
          selected: 0,
          onSelected: (_) {},
        ),
      ),
    );

    expect(
      _contrast(labelColor(tester, 'Todos'), selectedBackground),
      greaterThanOrEqualTo(4.5),
      reason: 'filtro elegido',
    );
    expect(
      _contrast(labelColor(tester, 'Vencidos'), unselectedBackground),
      greaterThanOrEqualTo(4.5),
      reason: 'filtro sin elegir',
    );
  });

  testWidgets('el icono de un filtro sin elegir se distingue del fondo', (
    tester,
  ) async {
    await tester.pumpApp(
      Material(
        child: FilterChip(
          label: const Text('Stock bajo'),
          avatar: const Icon(Icons.trending_down),
          onSelected: (_) {},
        ),
      ),
    );

    final icon = IconTheme.of(
      tester.element(find.byIcon(Icons.trending_down)),
    ).color!;

    // Mínimo AA para elementos gráficos.
    expect(_contrast(icon, unselectedBackground), greaterThanOrEqualTo(3));
  });
}
