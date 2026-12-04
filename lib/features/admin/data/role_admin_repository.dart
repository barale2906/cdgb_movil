import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';

/// Un permiso del sistema (`modulo.accion`).
@immutable
class SystemPermission {
  const SystemPermission({required this.id, required this.name});

  factory SystemPermission.fromJson(Json json) => SystemPermission(
    id: json['id'] as int,
    name: json['name'] as String,
  );

  final int id;
  final String name;

  String get action => name.substring(name.indexOf('.') + 1);
}

/// Módulo → sus permisos.
typedef PermissionGroups = Map<String, List<SystemPermission>>;

/// Altas, cambios y bajas de roles, y el catálogo de permisos.
class RoleAdminRepository {
  const RoleAdminRepository(this._dio);

  static const _roles = '/roles';

  final Dio _dio;

  Future<PermissionGroups> permissions() => apiCall(() async {
    final response = await _dio.get<dynamic>('/permissions');
    return {
      for (final entry in ApiResponse.object(response).entries)
        entry.key: [
          for (final item in entry.value as List<dynamic>)
            SystemPermission.fromJson(item as Json),
        ],
    };
  });

  /// Crea (sin [id]) o reemplaza un rol con sus permisos.
  Future<void> save({
    required String name,
    required List<int> permissionIds,
    int? id,
  }) {
    final data = {'name': name, 'permission_ids': permissionIds};
    return apiCall(
      () => id == null
          ? _dio.post<dynamic>(_roles, data: data)
          : _dio.put<dynamic>('$_roles/$id', data: data),
    );
  }

  Future<void> delete(int id) =>
      apiCall(() => _dio.delete<dynamic>('$_roles/$id'));
}

final roleAdminRepositoryProvider = Provider<RoleAdminRepository>(
  (ref) => RoleAdminRepository(ref.watch(dioProvider)),
);
