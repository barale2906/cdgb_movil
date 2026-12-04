import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';

/// Altas, cambios y bajas de productos, variantes y registros sanitarios.
class ProductAdminRepository {
  const ProductAdminRepository(this._dio);

  static const _products = '/generic-products';

  final Dio _dio;

  /// Crea el producto (sin [id]) o lo actualiza; devuelve su id.
  Future<int> saveProduct(ProductDraft draft, {int? id}) => apiCall(() async {
    if (id != null) {
      await _dio.put<dynamic>('$_products/$id', data: draft.toJson());
      return id;
    }
    final response = await _dio.post<dynamic>(_products, data: draft.toJson());
    return ApiResponse.object(response)['id'] as int;
  });

  Future<void> deleteProduct(int id) =>
      apiCall(() => _dio.delete<dynamic>('$_products/$id'));

  Future<void> saveVariant(int productId, VariantDraft draft, {int? id}) =>
      _save('$_products/$productId/variants', draft.toJson(), id);

  Future<void> deleteVariant(int productId, int id) =>
      apiCall(() => _dio.delete<dynamic>('$_products/$productId/variants/$id'));

  Future<void> saveRegistration(
    int variantId,
    RegistrationDraft draft, {
    int? id,
  }) => _save(_registrations(variantId), draft.toJson(), id);

  Future<void> deleteRegistration(int variantId, int id) => apiCall(
    () => _dio.delete<dynamic>('${_registrations(variantId)}/$id'),
  );

  String _registrations(int variantId) =>
      '/variants/$variantId/sanitary-registrations';

  Future<void> _save(String path, Map<String, dynamic> data, int? id) =>
      apiCall(
        () => id == null
            ? _dio.post<dynamic>(path, data: data)
            : _dio.put<dynamic>('$path/$id', data: data),
      );
}

final productAdminRepositoryProvider = Provider<ProductAdminRepository>(
  (ref) => ProductAdminRepository(ref.watch(dioProvider)),
);
