import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/notifications/data/app_notification.dart';
import 'package:sga_bojanini/features/notifications/presentation/notification_detail.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

import '../../helpers/fixtures.dart';

List<AppNotification> _consolidated() =>
    (fixture('notifications/consolidated_response.json')['data']
            as List<dynamic>)
        .map((e) => AppNotification.fromJson(e as Json))
        .toList();

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    await initializeDateFormatting(AppFormat.locale);
    l10n = await AppLocalizations.delegate.load(const Locale('es'));
  });

  List<String> lines(AppNotification notification) =>
      notificationDetail(l10n, notification).single.lines;

  AppNotification of(String type, Map<String, dynamic> data) =>
      AppNotification(id: '1', type: type, data: data);

  test('cada lote por vencer con fecha, plazo, cantidad y almacén', () {
    const first =
        'Gasa estéril — lote L-001, vence el 09/12/2026 (en 5 días). '
        'Quedan 10 unidades en Almacén Principal.';
    const second =
        'Aguja 21G — lote L-002, vence el 04/12/2026 (hoy). '
        'Quedan 2,5 unidades en Almacén Principal, Urgencias.';

    expect(lines(_consolidated()[0]), [first, second]);
  });

  test('productos bajo reorden e indica cuántos quedaron en el correo', () {
    expect(lines(_consolidated()[1]), [
      'Aguja 21G (000001): stock 3, reorden 10 — Urgencias.',
      '… y 129 más. La lista completa llega en el correo.',
    ]);
  });

  test('movimientos sin firmar con antigüedad, autor y receptor', () {
    final notification = of('pending_signatures', {
      'total': 1,
      'items': [
        {
          'document_number': 'SAL-000010',
          'type_label': 'Salida',
          'warehouse_name': 'Principal',
          'days_pending': 31,
          'created_by': 'Autora Prueba',
          'receiver_name': 'Receptor Prueba',
        },
      ],
    });

    const expected =
        'SAL-000010 (Salida) en Principal: 31 días sin firmar · '
        'Registró: Autora Prueba · Recibe: Receptor Prueba';

    expect(lines(notification), [expected]);
  });

  test('sensores con tendencia', () {
    expect(lines(_consolidated()[2]), [
      'Sensor TEMP-01: tendencia ascendente (confianza: high).',
    ]);
  });

  test('los resúmenes de texto van por secciones, sin las vacías', () {
    final sections = notificationDetail(
      l10n,
      of('sensor_calibration_alert', {
        'expired': <Object?>[],
        'expiring': <Object?>['Nevera 1 — vence mañana'],
      }),
    );

    expect(sections.single.title, 'Por vencer');
    expect(sections.single.lines, ['Nevera 1 — vence mañana']);
  });

  test('avisa cuando una lista de texto llega recortada', () {
    final notification = of('reorder_suggestions', {
      'items': <Object?>[
        for (var i = 0; i < storedTextLines; i++) 'Producto $i',
      ],
    });

    expect(lines(notification).last, 'La lista completa llega en el correo.');
  });

  test('sin listas no hay detalle', () {
    expect(notificationDetail(l10n, of('stock_below_reorder', {})), isEmpty);
    expect(
      notificationDetail(l10n, of('report_ready', {'export_id': 1})),
      isEmpty,
    );
  });
}
