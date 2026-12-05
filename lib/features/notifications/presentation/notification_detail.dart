import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/notifications/data/app_notification.dart';
import 'package:sga_bojanini/features/notifications/data/notification_items.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Grupo de líneas del detalle; `title` es `null` si no necesita encabezado.
typedef NotificationDetailSection = ({String? title, List<String> lines});

/// Máximo de líneas por lista que el backend guarda en los resúmenes de texto.
const storedTextLines = 20;

/// Detalle de una notificación que agrupa varios elementos. Vacío si no
/// tiene (incluidas las creadas antes de consolidar las alertas).
List<NotificationDetailSection> notificationDetail(
  AppLocalizations l10n,
  AppNotification notification,
) {
  final data = notification.data;

  List<NotificationDetailSection> items<T>(
    T Function(Map<String, dynamic>) parse,
    String Function(T) line,
  ) {
    final raw = _list(data['items']).whereType<Map<String, dynamic>>();
    if (raw.isEmpty) return const [];
    final total = data['total'];
    final hidden = total is num ? total.toInt() - raw.length : 0;
    return [
      (
        title: null,
        lines: [
          for (final item in raw) line(parse(item)),
          if (hidden > 0) l10n.notificationDetailMore(hidden),
        ],
      ),
    ];
  }

  List<NotificationDetailSection> texts(
    List<({String key, String? title})> lists, {
    bool capped = false,
  }) => [
    for (final list in lists)
      if (_list(data[list.key]) case final raw when raw.isNotEmpty)
        (
          title: list.title,
          lines: [
            for (final line in raw) '$line',
            if (capped && raw.length >= storedTextLines)
              l10n.notificationDetailFullList,
          ],
        ),
  ];

  return switch (notification.type) {
    'batch_expiring_soon' => items(
      ExpiringBatchItem.fromJson,
      (batch) => l10n.notificationExpiringLine(
        batch.productName,
        batch.batchNumber,
        AppFormat.date(batch.expiryDate),
        batch.daysUntilExpiry,
        AppFormat.decimal(batch.quantity, maxDecimals: 3),
        batch.warehouses,
      ),
    ),
    'stock_below_reorder' => items(
      LowStockItem.fromJson,
      (product) => l10n.notificationLowStockLine(
        product.productCode.isEmpty
            ? product.productName
            : '${product.productName} (${product.productCode})',
        product.currentStock,
        product.reorderPoint,
        product.warehouseName,
      ),
    ),
    'condition_trend_alert' => items(
      SensorTrendItem.fromJson,
      (trend) => l10n.notificationTrendLine(
        trend.sensorCode,
        trend.direction,
        trend.confidence,
      ),
    ),
    'pending_signatures' => items(
      PendingSignatureItem.fromJson,
      (document) => [
        l10n.notificationPendingLine(
          document.documentNumber,
          document.typeLabel,
          document.warehouseName,
          document.daysPending,
        ),
        if (document.createdBy case final author?)
          l10n.pendingRegisteredBy(author),
        if (document.receiverName case final receiver?)
          l10n.pendingReceiver(receiver),
      ].join(' · '),
    ),
    'reorder_suggestions' => texts([(key: 'items', title: null)], capped: true),
    'asset_maintenance_alert' => texts([
      (key: 'overdue', title: l10n.notificationSectionOverdue),
      (key: 'upcoming', title: l10n.notificationSectionUpcoming),
    ], capped: true),
    'asset_expiration_alert' => texts([
      (key: 'warranties', title: l10n.notificationSectionWarranties),
      (key: 'certificates', title: l10n.notificationSectionCertificates),
    ]),
    'sensor_calibration_alert' => texts([
      (key: 'expired', title: l10n.notificationSectionExpired),
      (key: 'expiring', title: l10n.notificationSectionExpiring),
    ]),
    _ => const [],
  };
}

List<Object?> _list(Object? value) => value is List<Object?> ? value : const [];
