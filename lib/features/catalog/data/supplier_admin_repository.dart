import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_variant.dart';

/// Resultado de asignar una categoría completa.
typedef CategoryAssignment = ({int assigned, int skipped});

/// Altas, cambios y bajas de proveedores y de las variantes que suministran.
class SupplierAdminRepository {
  const SupplierAdminRepository(this._dio);

  static const _suppliers = '/suppliers';

  final Dio _dio;

  /// Crea el proveedor (sin [id]) o lo actualiza; devuelve su id.
  Future<int> saveSupplier(SupplierDraft draft, {int? id}) => apiCall(() async {
    if (id != null) {
      await _dio.put<dynamic>('$_suppliers/$id', data: draft.toJson());
      return id;
    }
    final response = await _dio.post<dynamic>(_suppliers, data: draft.toJson());
    return ApiResponse.object(response)['id'] as int;
  });

  Future<void> deleteSupplier(int id) =>
      apiCall(() => _dio.delete<dynamic>('$_suppliers/$id'));

  Future<List<SupplierVariant>> variants(int supplierId) => apiCall(() async {
    final response = await _dio.get<dynamic>(_variants(supplierId));
    return ApiResponse.list(response, SupplierVariant.fromJson);
  });

  Future<void> assign(
    int supplierId,
    int variantId,
    SupplierTermsDraft terms,
  ) => apiCall(
    () => _dio.post<dynamic>(
      '${_variants(supplierId)}/$variantId',
      data: terms.toJson(),
    ),
  );

  Future<void> updateTerms(
    int supplierId,
    int variantId,
    SupplierTermsDraft terms,
  ) => apiCall(
    () => _dio.put<dynamic>(
      '${_variants(supplierId)}/$variantId',
      data: terms.toJson(),
    ),
  );

  Future<void> remove(int supplierId, int variantId) => apiCall(
    () => _dio.delete<dynamic>('${_variants(supplierId)}/$variantId'),
  );

  /// Asigna todas las variantes activas de una categoría.
  Future<CategoryAssignment> assignCategory(
    int supplierId,
    int categoryId,
    SupplierTermsDraft terms,
  ) => apiCall(() async {
    final response = await _dio.post<dynamic>(
      '${_variants(supplierId)}/by-category',
      data: {'category_id': categoryId, ...terms.toSharedJson()},
    );
    final data = ApiResponse.object(response);
    return (assigned: data['assigned'] as int, skipped: data['skipped'] as int);
  });

  /// Quita las variantes de una categoría; devuelve cuántas eran.
  Future<int> removeCategory(int supplierId, int categoryId) =>
      apiCall(() async {
        final response = await _dio.delete<dynamic>(
          '${_variants(supplierId)}/by-category',
          data: {'category_id': categoryId},
        );
        return ApiResponse.object(response)['removed'] as int;
      });

  String _variants(int supplierId) => '$_suppliers/$supplierId/variants';
}

final supplierAdminRepositoryProvider = Provider<SupplierAdminRepository>(
  (ref) => SupplierAdminRepository(ref.watch(dioProvider)),
);
