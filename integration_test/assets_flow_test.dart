import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/app_driver.dart';

void main() {
  AppDriver.init();

  testWidgets(
    'activos: registrar, editar, programar, cancelar y eliminar',
    (tester) async {
      final app = AppDriver(tester);
      final name =
          'Prueba integración ${DateTime.now().millisecondsSinceEpoch}';

      await app.launch();
      await app.login();
      await app.openTab('Activos');

      // Registrar.
      await app.tapTooltip('Nuevo activo');
      await app.enter('Nombre', name);
      await app.pick('Categoría', 'Equipo biomédico');
      // Las sedes y sitios dependen de los datos locales: sirve cualquiera.
      await app.pickFirst('Sede');
      await app.pickFirst('Lugar');
      await app.enter('Marca', 'MarcaPrueba');
      await app.tapButton('Guardar');
      await app.waitForText('Activo registrado.');

      // Buscarlo en la lista y abrir la ficha.
      await app.enter('Buscar por nombre o código', name);
      await app.settle(const Duration(seconds: 3));
      // El texto también está escrito en el buscador: la ficha es el último.
      await app.tapText(name, last: true);
      await app.waitForText('MarcaPrueba');

      // Editar.
      await app.tapText('Editar datos');
      await app.enter('Modelo', 'MOD-1');
      await app.tapButton('Guardar');
      await app.waitForText('Datos del activo guardados.');
      await app.waitForText('MOD-1');

      // Hoja de vida técnica.
      await app.tapText('Editar hoja de vida técnica');
      await app.enter('Fabricante', 'Fabricante de prueba');
      await app.tapButton('Guardar');
      await app.waitForText('Hoja de vida técnica guardada.');
      await app.waitForText('Fabricante de prueba');

      // Programar un mantenimiento.
      await app.tapText('Programar mantenimiento');
      await app.pick('Tipo de mantenimiento', 'Inspección');
      await app.pickToday('Fecha programada');
      await app.tapButton('Programar mantenimiento');
      await app.waitForText('Mantenimiento programado.');

      // Con un mantenimiento programado el servidor no deja eliminarlo.
      await app.tapText('Eliminar activo');
      await app.tapText('Eliminar activo', last: true);
      await app.waitFor(
        find.textContaining('regístrelo como baja'),
        reason: 'el motivo del rechazo',
      );

      // Cancelar el mantenimiento desde la bandeja.
      final router = GoRouter.of(tester.element(find.byType(Scaffold).last))
        ..go('/maintenance');
      await app.settle(const Duration(seconds: 3));
      await app.tapText(name, last: true);
      await app.tapText('Cancelar mantenimiento');
      await app.enter('Motivo de la cancelación', 'Prueba de integración');
      await app.tapText('Cancelar mantenimiento', last: true);
      await app.waitForText('Mantenimiento cancelado.');

      // Volver a la ficha.
      router.go('/assets');
      await app.settle(const Duration(seconds: 3));
      await app.enter('Buscar por nombre o código', name);
      await app.settle(const Duration(seconds: 3));
      await app.tapText(name, last: true);
      await app.waitForText('MarcaPrueba');

      // Sin registros atados, eliminar (borrado lógico).
      await app.tapText('Eliminar activo');
      await app.tapText('Eliminar activo', last: true);
      await app.waitForText('Activo eliminado.');
    },
  );
}
