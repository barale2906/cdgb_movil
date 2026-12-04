import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_image.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_stubs.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const _svg = '''
<?xml version="1.0" standalone="no" ?>
<svg width="114" height="60" viewBox="0 0 114 60" version="1.1">
  <g id="bars" fill="rgb(0,0,0)" stroke="none">
    <rect x="0" y="0" width="4" height="60" />
    <rect x="6" y="0" width="2" height="60" />
  </g>
</svg>''';

void main() {
  test('lee el ancho y las barras del dibujo del servidor', () {
    final image = BarcodeImage.parse(_svg)!;

    expect(image.width, 114);
    expect(image.bars, [(x: 0.0, width: 4.0), (x: 6.0, width: 2.0)]);
    expect(BarcodeImage.parse('<html></html>'), isNull);
    expect(BarcodeImage.parse('<svg width="10"></svg>'), isNull);
  });

  group('pantallas', () {
    late AppHarness harness;
    List<String> shared() => [
      for (final (name, _) in harness.sharedFiles) name,
    ];

    setUp(() => harness = AppHarness());

    Future<void> openCatalog(
      WidgetTester tester, {
      List<String> permissions = const [
        'generic-products.ver',
        'generic-products.barcode',
      ],
      bool tallScreen = true,
    }) async {
      if (tallScreen) useTallScreen(tester);
      harness
        ..stubSignedInUser(
          permissions: permissions,
          menu: 'auth/menu_catalog_response.json',
        )
        ..storeSession();
      stubCatalogLists(harness.adapter);
      harness.adapter
        ..on('GET', '/generic-products/5', body: simpleProductBody())
        ..onBytes('GET', '/generic-products/5/barcode', utf8.encode(_svg))
        ..onBytes('GET', '/generic-products/5/barcode/print', [1, 2])
        ..onBytes('GET', '/generic-products/barcodes/list', [1, 2, 3]);
      await harness.pump(tester);
      await tester.tap(find.text('Catálogo').last);
      await AppHarness.settle(tester);
    }

    Future<void> openLabel(WidgetTester tester) async {
      await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
      await tapAndSettle(
        tester,
        find.byTooltip('Opciones de Gasa estéril 10x10'),
      );
      await tapAndSettle(tester, find.text('Etiqueta de código de barras'));
    }

    testWidgets('sin permiso no ofrece etiquetas', (tester) async {
      await openCatalog(tester, permissions: ['generic-products.ver']);

      expect(
        find.byTooltip('Compartir lista de códigos de barras'),
        findsNothing,
      );
      await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
      expect(find.byTooltip('Opciones de Gasa estéril 10x10'), findsNothing);
    });

    testWidgets('muestra la etiqueta y la comparte', (tester) async {
      await openCatalog(tester);
      await openLabel(tester);

      await tapAndSettle(tester, find.text('Compartir para imprimir'));

      expect(
        find.bySemanticsLabel(RegExp('^Código de barras')),
        findsOneWidget,
      );
      expect(shared(), ['etiqueta-5.html']);
    });

    testWidgets('comparte la lista de códigos', (tester) async {
      await openCatalog(tester);

      await tapAndSettle(
        tester,
        find.byTooltip('Compartir lista de códigos de barras'),
      );

      expect(shared(), ['codigos-de-barras.html']);
    });

    testWidgets('si la descarga falla, lo explica', (tester) async {
      // Las respuestas se usan en el orden en que se programan.
      harness.adapter.on(
        'GET',
        '/generic-products/barcodes/list',
        status: 403,
        body: errorBody('No tiene permiso para descargar.'),
      );
      await openCatalog(tester);

      await tapAndSettle(
        tester,
        find.byTooltip('Compartir lista de códigos de barras'),
      );

      expect(shared(), isEmpty);
      expect(find.text('No tiene permiso para descargar.'), findsOneWidget);
    });

    testWidgets('con texto al 200 % no se corta nada', (tester) async {
      phoneWithDoubleText(tester);
      await openCatalog(tester, tallScreen: false);
      await openLabel(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
