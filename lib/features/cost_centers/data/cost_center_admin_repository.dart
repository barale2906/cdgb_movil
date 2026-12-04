import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/clinical/clinical_template.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_drafts.dart';

/// Altas, cambios y bajas de centros de costo, servicios, tarifas y
/// plantillas de evolución.
class CostCenterAdminRepository {
  const CostCenterAdminRepository(this._dio);

  static const _centers = '/cost-centers';
  static const _services = '/medical-services';
  static const _templates = '/clinical-templates';

  final Dio _dio;

  Future<void> saveCenter(CostCenterDraft draft, {int? id}) =>
      _save(_centers, draft.toJson(), id);

  Future<void> deleteCenter(int id) => _delete('$_centers/$id');

  Future<void> saveService(ServiceDraft draft, {int? id}) =>
      _save(_services, draft.toJson(), id);

  Future<void> deleteService(int id) => _delete('$_services/$id');

  Future<void> savePrice(int procedureId, PriceDraft draft, {int? id}) =>
      _save(_prices(procedureId), draft.toJson(), id);

  Future<void> deletePrice(int procedureId, int id) =>
      _delete('${_prices(procedureId)}/$id');

  Future<List<ClinicalTemplate>> templates() => apiCall(() async {
    final response = await _dio.get<dynamic>(_templates);
    return ApiResponse.list(response, ClinicalTemplate.fromJson);
  });

  Future<ClinicalTemplate> template(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>('$_templates/$id');
    return ClinicalTemplate.fromJson(ApiResponse.object(response));
  });

  Future<void> saveTemplate(TemplateDraft draft, {int? id}) =>
      _save(_templates, draft.toJson(), id);

  Future<void> deleteTemplate(int id) => _delete('$_templates/$id');

  String _prices(int procedureId) => '/procedures/$procedureId/prices';

  /// `POST` a la colección sin [id]; `PUT` al elemento con él.
  Future<void> _save(String collection, Object data, int? id) => apiCall(
    () => id == null
        ? _dio.post<dynamic>(collection, data: data)
        : _dio.put<dynamic>('$collection/$id', data: data),
  );

  Future<void> _delete(String path) =>
      apiCall(() => _dio.delete<dynamic>(path));
}

final costCenterAdminRepositoryProvider = Provider<CostCenterAdminRepository>(
  (ref) => CostCenterAdminRepository(ref.watch(dioProvider)),
);
