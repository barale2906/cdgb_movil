import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';

import 'support/app_driver.dart';

/// Pantallas de la paridad con el web: solo se abren, no escriben nada.
const _screens = [
  '/warehouses',
  '/warehouses/new',
  '/catalog',
  '/catalog/settings',
  '/catalog/products/new',
  '/catalog/suppliers',
  '/catalog/suppliers/new',
  '/purchasing/approval-flows',
  '/purchasing/expense-supplier/new',
  '/cost-centers',
  '/cost-centers/centers/new',
  '/cost-centers/services/new',
  '/cost-centers/templates/new',
  '/clinical-records',
  '/admin',
  '/admin/users/new',
  '/admin/roles/new',
  '/assets',
  '/assets/catalogs/categories/new',
  '/assets/catalogs/sites/new',
  '/maintenance',
  '/monitoring',
  '/monitoring/sensors/new',
];

void main() {
  AppDriver.init();

  testWidgets('las pantallas de la paridad cargan contra el backend local', (
    tester,
  ) async {
    final app = AppDriver(tester);
    await app.launch();
    await app.login();

    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    final failed = <String>[];
    final withoutAccess = <String>[];

    for (final screen in _screens) {
      router.go(screen);
      await app.settle(const Duration(seconds: 2));
      await app.waitUntilLoaded(find.byType(SkeletonList));

      final location = router.routerDelegate.currentConfiguration.uri.path;
      if (location != screen) withoutAccess.add('$screen → $location');
      if (find.byType(ErrorState).evaluate().isNotEmpty) {
        failed.add('$screen: ${app.visibleTexts()}');
      }
    }

    // Queda en la salida: dice qué pantallas no se pudieron revisar.
    debugPrint('Sin acceso para el usuario de pruebas: $withoutAccess');
    expect(failed, isEmpty, reason: failed.join('\n'));
  });
}
