import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow.dart';

/// Datos de un flujo. Los pasos se aprueban en el orden de la lista.
@immutable
class ApprovalFlowDraft {
  const ApprovalFlowDraft({
    required this.name,
    required this.steps,
    this.minimumAmount,
    this.isActive = true,
    this.entityType = 'purchase_order',
    this.otherConditions = const {},
  });

  /// Copia de [flow] sin cambios (para activar o desactivar).
  factory ApprovalFlowDraft.from(ApprovalFlow flow, {bool? isActive}) =>
      ApprovalFlowDraft(
        name: flow.name,
        entityType: flow.entityType,
        isActive: isActive ?? flow.isActive,
        minimumAmount: flow.minimumAmount,
        otherConditions: flow.conditions,
        steps: [
          for (final step in flow.steps)
            (roleId: step.roleId, isRequired: step.isRequired),
        ],
      );

  final String name;
  final String entityType;
  final bool isActive;
  final double? minimumAmount;

  /// Condiciones que la app no edita y se conservan.
  final Map<String, dynamic> otherConditions;
  final List<({int roleId, bool isRequired})> steps;

  Map<String, Object?> toJson() {
    final conditions = {
      ...otherConditions,
      approvalMinimumKey: ?minimumAmount,
    };
    if (minimumAmount == null) {
      conditions
        ..remove(approvalMinimumKey)
        ..remove('min_amount');
    } else {
      conditions.remove('min_amount');
    }
    return {
      'name': name,
      'entity_type': entityType,
      'is_active': isActive,
      'conditions': conditions.isEmpty ? null : conditions,
      'steps': [
        for (final (index, step) in steps.indexed)
          {
            'step_order': index + 1,
            'role_id': step.roleId,
            'is_required': step.isRequired,
          },
      ],
    };
  }
}

class ApprovalFlowRepository {
  const ApprovalFlowRepository(this._dio);

  static const _flows = '/approval-flows';

  final Dio _dio;

  Future<List<ApprovalFlow>> flows() => apiCall(() async {
    final response = await _dio.get<dynamic>(_flows);
    return ApiResponse.list(response, ApprovalFlow.fromJson);
  });

  Future<ApprovalFlow> flow(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>('$_flows/$id');
    return ApprovalFlow.fromJson(ApiResponse.object(response));
  });

  Future<void> save(ApprovalFlowDraft draft, {int? id}) => apiCall(
    () => id == null
        ? _dio.post<dynamic>(_flows, data: draft.toJson())
        : _dio.put<dynamic>('$_flows/$id', data: draft.toJson()),
  );

  Future<void> delete(int id) =>
      apiCall(() => _dio.delete<dynamic>('$_flows/$id'));
}

final approvalFlowRepositoryProvider = Provider<ApprovalFlowRepository>(
  (ref) => ApprovalFlowRepository(ref.watch(dioProvider)),
);
