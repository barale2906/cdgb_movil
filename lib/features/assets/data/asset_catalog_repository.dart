import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_drafts.dart';

/// Administración de categorías y sitios de activos (las sedes están en
/// `core/sites`). Las escrituras no se reintentan.
class AssetCatalogRepository {
  const AssetCatalogRepository(this._dio);

  static const _categories = '/assets/categories';
  static const _places = '/assets/places';

  final Dio _dio;

  Future<List<AssetCategory>> categories({
    String search = '',
    bool activeOnly = true,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      _categories,
      queryParameters: {
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (activeOnly) 'is_active': 1,
      },
    );
    return ApiResponse.list(response, AssetCategory.fromJson);
  });

  Future<void> saveCategory(CategoryDraft draft, {int? id}) =>
      _save(_categories, draft.toJson(), id);

  Future<void> savePlace(PlaceDraft draft, {int? id}) =>
      _save(_places, draft.toJson(), id);

  Future<void> deleteCategory(int id) => _delete('$_categories/$id');

  Future<void> deletePlace(int id) => _delete('$_places/$id');

  Future<void> _save(String path, Map<String, Object?> data, int? id) =>
      apiCall(() async {
        if (id == null) {
          await _dio.post<dynamic>(path, data: data);
        } else {
          await _dio.put<dynamic>('$path/$id', data: data);
        }
      });

  Future<void> _delete(String path) => apiCall(() async {
    await _dio.delete<dynamic>(path);
  });
}

final assetCatalogRepositoryProvider = Provider<AssetCatalogRepository>(
  (ref) => AssetCatalogRepository(ref.watch(dioProvider)),
);
