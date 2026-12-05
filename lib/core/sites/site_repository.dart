import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/core/sites/site.dart';

/// Sede para crear o editar.
@immutable
class SiteDraft {
  const SiteDraft({required this.name, required this.isActive, this.address});

  final String name;
  final String? address;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'name': name,
    'address': address,
    'is_active': isActive,
  };
}

/// Sedes (`/sites`). Las escrituras no se reintentan.
class SiteRepository {
  const SiteRepository(this._dio);

  static const _path = '/sites';

  final Dio _dio;

  /// Sedes con sus sitios; con [activeOnly] se omiten también los sitios
  /// inactivos.
  Future<List<Site>> list({String search = '', bool activeOnly = true}) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(
          _path,
          queryParameters: {
            if (search.trim().isNotEmpty) 'search': search.trim(),
            if (activeOnly) 'is_active': 1,
          },
        );
        return ApiResponse.list(response, Site.fromJson);
      });

  /// Crea la sede (sin [id]) o la actualiza. Devuelve su id si el servidor lo
  /// informa.
  Future<int?> save(SiteDraft draft, {int? id}) => apiCall(() async {
    final response = id == null
        ? await _dio.post<dynamic>(_path, data: draft.toJson())
        : await _dio.put<dynamic>('$_path/$id', data: draft.toJson());
    return ApiResponse.objectOrNull(response)?['id'] as int?;
  });

  Future<void> delete(int id) => apiCall(() async {
    await _dio.delete<dynamic>('$_path/$id');
  });
}

final siteRepositoryProvider = Provider<SiteRepository>(
  (ref) => SiteRepository(ref.watch(dioProvider)),
);
