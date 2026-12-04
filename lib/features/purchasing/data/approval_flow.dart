// Las condiciones vacías llegan como `[]` (PHP): se leen con conversor propio.
// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/models/named_ref.dart';

part 'approval_flow.freezed.dart';
part 'approval_flow.g.dart';

/// Condición de monto mínimo, con la clave que guarda el web.
const approvalMinimumKey = 'amount_gte';

Map<String, dynamic> _conditionsFromJson(Object? raw) =>
    raw is Map<String, dynamic> ? raw : const {};

@freezed
abstract class ApprovalStep with _$ApprovalStep {
  const factory ApprovalStep({
    required int stepOrder,
    required int roleId,
    @Default(true) bool isRequired,
    NamedRef? role,
  }) = _ApprovalStep;

  factory ApprovalStep.fromJson(Map<String, dynamic> json) =>
      _$ApprovalStepFromJson(json);
}

/// Quién aprueba las órdenes y desde qué monto (`ApprovalFlowResource`).
@freezed
abstract class ApprovalFlow with _$ApprovalFlow {
  const factory ApprovalFlow({
    required int id,
    required String name,
    required String entityType,
    @JsonKey(fromJson: _conditionsFromJson)
    @Default(<String, dynamic>{})
    Map<String, dynamic> conditions,
    @Default(true) bool isActive,
    @Default([]) List<ApprovalStep> steps,
  }) = _ApprovalFlow;

  const ApprovalFlow._();

  factory ApprovalFlow.fromJson(Map<String, dynamic> json) =>
      _$ApprovalFlowFromJson(json);

  /// `null` si el flujo sirve para cualquier monto.
  double? get minimumAmount {
    final value = conditions[approvalMinimumKey] ?? conditions['min_amount'];
    return value == null ? null : double.tryParse('$value');
  }
}
