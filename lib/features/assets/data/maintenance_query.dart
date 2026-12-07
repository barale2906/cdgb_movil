import 'package:flutter/foundation.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';

/// Filtros del listado de mantenimientos (y de su exportación).
@immutable
class MaintenanceQuery {
  const MaintenanceQuery({
    this.status,
    this.overdue = false,
    this.search = '',
    this.type,
    this.assetType,
    this.siteId,
    this.month,
  });

  final MaintenanceStatus? status;
  final bool overdue;
  final String search;
  final MaintenanceType? type;
  final AssetType? assetType;
  final int? siteId;

  /// Cualquier día del mes consultado; sin él, todas las fechas.
  final DateTime? month;

  Map<String, Object> toParams() => {
    if (status != null) 'status': status!.value,
    if (overdue) 'overdue': true,
    if (search.trim().isNotEmpty) 'search': search.trim(),
    if (type != null) 'maintenance_type': type!.value,
    if (assetType != null) 'asset_type': assetType!.value,
    'site_id': ?siteId,
    if (month case final value?) ...{
      'from': ColombiaTime.formatDate(DateTime(value.year, value.month)),
      'to': ColombiaTime.formatDate(DateTime(value.year, value.month + 1, 0)),
    },
  };

  @override
  bool operator ==(Object other) =>
      other is MaintenanceQuery &&
      other.status == status &&
      other.overdue == overdue &&
      other.search == search &&
      other.type == type &&
      other.assetType == assetType &&
      other.siteId == siteId &&
      other.month == month;

  @override
  int get hashCode =>
      Object.hash(status, overdue, search, type, assetType, siteId, month);
}
