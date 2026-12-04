import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_download.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/assets/data/assets_repository.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_repository.dart';

/// Etiquetas QR y exportaciones de activos, con los mismos filtros de las
/// listas.
class AssetExportRepository {
  const AssetExportRepository(this._dio);

  static const _labels = '/assets/labels';

  final Dio _dio;

  /// Etiqueta (PDF) de un activo.
  Future<Uint8List> label(int assetId) =>
      apiDownload(_dio, _labels, queryParameters: {'ids': '$assetId'});

  /// Etiquetas (PDF) de los activos que cumplen [query]; el servidor limita
  /// cuántas se imprimen a la vez.
  Future<Uint8List> labels(AssetQuery query) =>
      apiDownload(_dio, _labels, queryParameters: query.toParams());

  /// Inventario en Excel.
  Future<Uint8List> inventory(AssetQuery query) => apiDownload(
    _dio,
    '/assets/reports/inventory',
    queryParameters: query.toParams(),
  );

  /// Cronograma de mantenimiento en Excel.
  Future<Uint8List> maintenanceSchedule(MaintenanceQuery query) => apiDownload(
    _dio,
    '/assets/reports/maintenance-schedule',
    queryParameters: query.toParams(),
  );
}

final assetExportRepositoryProvider = Provider<AssetExportRepository>(
  (ref) => AssetExportRepository(ref.watch(dioProvider)),
);
