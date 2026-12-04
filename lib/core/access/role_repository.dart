import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';

/// Consulta de roles (`roles.ver`).
class RoleRepository {
  const RoleRepository(this._dio);

  final Dio _dio;

  Future<List<Role>> roles() => apiCall(() async {
    final response = await _dio.get<dynamic>('/roles');
    return ApiResponse.list(response, Role.fromJson);
  });
}

final roleRepositoryProvider = Provider<RoleRepository>(
  (ref) => RoleRepository(ref.watch(dioProvider)),
);

final FutureProvider<List<Role>> rolesProvider =
    FutureProvider.autoDispose<List<Role>>(
      (ref) => ref.watch(roleRepositoryProvider).roles(),
    );

const roleViewPermission = 'roles.ver';
