import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/core/users/user_drafts.dart';

/// Filtros de la lista de usuarios.
@immutable
class UsersQuery {
  const UsersQuery({this.search = '', this.isActive});

  /// Nombre o correo.
  final String search;

  /// `null` = activos e inactivos.
  final bool? isActive;

  Map<String, Object> toParams() => {
    if (search.isNotEmpty) 'search': search,
    if (isActive case final active?) 'is_active': active ? 1 : 0,
  };

  @override
  bool operator ==(Object other) =>
      other is UsersQuery &&
      other.search == search &&
      other.isActive == isActive;

  @override
  int get hashCode => Object.hash(search, isActive);
}

/// Recursos que se asignan a un usuario.
enum AssignmentKind {
  warehouses(listPath: '/warehouses', field: 'warehouse_ids'),
  sensors(listPath: '/sensors', field: 'sensor_ids')
  ;

  const AssignmentKind({required this.listPath, required this.field});

  final String listPath;
  final String field;

  String userPath(int userId) => '/users/$userId/$name';
}

/// Usuarios y sus asignaciones (`docs/app-movil/02-auth.md` del backend).
class UserRepository {
  const UserRepository(this._dio);

  static const _users = '/users';

  final Dio _dio;

  Future<PagedList<AuthUser>> page(
    UsersQuery query, {
    int page = 1,
    int perPage = ApiResponse.defaultPageSize,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      _users,
      queryParameters: {...query.toParams(), 'page': page, 'per_page': perPage},
    );
    return ApiResponse.page(response, AuthUser.fromJson);
  });

  /// Todos los usuarios, recorriendo las páginas.
  Future<List<AuthUser>> all() async {
    final users = <AuthUser>[];
    var next = 1;
    var hasMore = true;
    while (hasMore) {
      final result = await page(
        const UsersQuery(),
        page: next++,
        perPage: ApiResponse.maxPageSize,
      );
      users.addAll(result.items);
      hasMore = result.meta.hasMore;
    }
    return users;
  }

  Future<AuthUser> user(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>('$_users/$id');
    return AuthUser.fromJson(ApiResponse.object(response));
  });

  Future<AuthUser> create(UserDraft draft) => apiCall(() async {
    final response = await _dio.post<dynamic>(_users, data: draft.toJson());
    return AuthUser.fromJson(ApiResponse.object(response));
  });

  /// Reemplaza los datos de un usuario.
  Future<void> update(int id, UserDraft draft) =>
      apiCall(() => _dio.put<dynamic>('$_users/$id', data: draft.toJson()));

  Future<void> delete(int id) =>
      apiCall(() => _dio.delete<dynamic>('$_users/$id'));

  /// Recursos que quien administra puede asignar.
  Future<List<NamedRef>> assignable(AssignmentKind kind) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      kind.listPath,
      queryParameters: {if (kind == AssignmentKind.sensors) 'is_active': 1},
    );
    return ApiResponse.list(response, NamedRef.fromJson);
  });

  Future<List<NamedRef>> assigned(int userId, AssignmentKind kind) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(kind.userPath(userId));
        return ApiResponse.list(response, NamedRef.fromJson);
      });

  /// Reemplaza el conjunto completo.
  Future<void> assign(int userId, AssignmentKind kind, List<int> ids) =>
      apiCall(
        () => _dio.put<dynamic>(kind.userPath(userId), data: {kind.field: ids}),
      );
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(dioProvider)),
);
