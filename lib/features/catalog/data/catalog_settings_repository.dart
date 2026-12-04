import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';

/// Categorías, unidades de medida y clasificaciones. Sin caché: se
/// administra lo que hay hoy en el servidor, incluidos los inactivos.
class CatalogSettingsRepository {
  const CatalogSettingsRepository(this._dio);

  final Dio _dio;

  Future<List<ProductCategory>> categories({String search = ''}) =>
      _list(CatalogKind.categories, search, ProductCategory.fromJson);

  Future<List<UnitOfMeasure>> units({String search = ''}) =>
      _list(CatalogKind.units, search, UnitOfMeasure.fromJson);

  Future<List<ProductClassification>> classifications({String search = ''}) =>
      _list(
        CatalogKind.classifications,
        search,
        ProductClassification.fromJson,
      );

  /// El servidor no busca ni pagina presentaciones: llegan todas.
  Future<List<ProductPresentation>> presentations() =>
      _list(CatalogKind.presentations, '', ProductPresentation.fromJson);

  Future<ProductCategory> category(int id) =>
      _show(CatalogKind.categories, id, ProductCategory.fromJson);

  Future<UnitOfMeasure> unit(int id) =>
      _show(CatalogKind.units, id, UnitOfMeasure.fromJson);

  Future<ProductClassification> classification(int id) =>
      _show(CatalogKind.classifications, id, ProductClassification.fromJson);

  /// Crea el registro (sin [id]) o lo actualiza.
  Future<void> save(CatalogDraft draft, {int? id}) => apiCall(
    () => id == null
        ? _dio.post<dynamic>(draft.kind.path, data: draft.toJson())
        : _dio.put<dynamic>('${draft.kind.path}/$id', data: draft.toJson()),
  );

  Future<void> delete(CatalogKind kind, int id) =>
      apiCall(() => _dio.delete<dynamic>('${kind.path}/$id'));

  Future<List<T>> _list<T>(
    CatalogKind kind,
    String search,
    T Function(Json) parse,
  ) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      kind.path,
      queryParameters: {if (search.isNotEmpty) 'search': search},
    );
    return ApiResponse.list(response, parse);
  });

  Future<T> _show<T>(CatalogKind kind, int id, T Function(Json) parse) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>('${kind.path}/$id');
        return parse(ApiResponse.object(response));
      });
}

final catalogSettingsRepositoryProvider = Provider<CatalogSettingsRepository>(
  (ref) => CatalogSettingsRepository(ref.watch(dioProvider)),
);
