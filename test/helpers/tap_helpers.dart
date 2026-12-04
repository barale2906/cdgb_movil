import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Toca [finder] y espera. Solo desplaza si hace falta: `ensureVisible` sobre
/// algo ya visible dentro de una pestaña desplazaría también las pestañas.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await AppHarness.settle(tester, frames: 2);
  }
  await tester.tap(finder);
  await AppHarness.settle(tester);
}

/// Pantalla alta, para que los formularios largos estén a la vista.
void useTallScreen(WidgetTester tester, {double height = 3000}) {
  tester.view
    ..physicalSize = Size(800, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
