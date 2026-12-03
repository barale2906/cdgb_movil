import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/features/warehouse/data/location.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';

/// Gestión de almacenes, zonas y ubicaciones. Las lecturas por id no usan
/// la caché: lo que se edita debe ser lo que hay hoy en el servidor.
class WarehouseAdminRepository {
  const WarehouseAdminRepository(this._dio);

  final Dio _dio;

  Future<WarehouseSummary> warehouse(int id) =>
      _read('/warehouses/$id', WarehouseSummary.fromJson);

  Future<Zone> zone(int id) => _read('/zones/$id', Zone.fromJson);

  Future<Location> location(int id) =>
      _read('/locations/$id', Location.fromJson);

  /// Usuarios con acceso explícito al almacén.
  Future<List<AuthUser>> users(int warehouseId) => apiCall(() async {
    final response = await _dio.get<dynamic>('/warehouses/$warehouseId/users');
    return ApiResponse.list(response, AuthUser.fromJson);
  });

  Future<WarehouseSummary> createWarehouse(WarehouseDraft draft) =>
      apiCall(() async {
        final response = await _dio.post<dynamic>(
          '/warehouses',
          data: draft.toJson(),
        );
        return WarehouseSummary.fromJson(ApiResponse.object(response));
      });

  Future<void> updateWarehouse(int id, WarehouseDraft draft) =>
      apiCall(() => _dio.put<dynamic>('/warehouses/$id', data: draft.toJson()));

  Future<void> deleteWarehouse(int id) => _delete('/warehouses/$id');

  Future<void> createZone(ZoneDraft draft) =>
      apiCall(() => _dio.post<dynamic>('/zones', data: draft.toJson()));

  Future<void> updateZone(int id, ZoneDraft draft) =>
      apiCall(() => _dio.put<dynamic>('/zones/$id', data: draft.toJson()));

  Future<void> deleteZone(int id) => _delete('/zones/$id');

  Future<void> createLocation(LocationDraft draft) =>
      apiCall(() => _dio.post<dynamic>('/locations', data: draft.toJson()));

  Future<void> updateLocation(int id, LocationDraft draft) =>
      apiCall(() => _dio.put<dynamic>('/locations/$id', data: draft.toJson()));

  Future<void> deleteLocation(int id) => _delete('/locations/$id');

  Future<T> _read<T>(String path, T Function(Map<String, dynamic>) parse) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(path);
        return parse(ApiResponse.object(response));
      });

  Future<void> _delete(String path) =>
      apiCall(() => _dio.delete<dynamic>(path));
}

final warehouseAdminRepositoryProvider = Provider<WarehouseAdminRepository>(
  (ref) => WarehouseAdminRepository(ref.watch(dioProvider)),
);
