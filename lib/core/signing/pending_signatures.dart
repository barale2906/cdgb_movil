import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/auth/session_controller.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';

part 'pending_signatures.freezed.dart';
part 'pending_signatures.g.dart';

/// Conteos de comprobantes sin firmar
/// (`GET /movement-documents/pending-signatures/summary`).
@freezed
abstract class PendingSummary with _$PendingSummary {
  const factory PendingSummary({
    /// Pendientes de los almacenes del usuario (0 sin `stock.ver`).
    @Default(0) int total,

    /// Con [warningDays] días o más; incluye los vencidos.
    @Default(0) int warning,

    /// Con [overdueDays] días o más.
    @Default(0) int overdue,

    /// Esperan la firma de recepción del usuario.
    @Default(0) int assignedToMe,
    @Default(20) int warningDays,
    @Default(30) int overdueDays,
  }) = _PendingSummary;

  const PendingSummary._();

  factory PendingSummary.fromJson(Map<String, dynamic> json) =>
      _$PendingSummaryFromJson(json);

  bool get isEmpty => total == 0 && assignedToMe == 0;

  /// Cuántos comprobantes tiene a la vista el usuario.
  int get badgeCount => total > assignedToMe ? total : assignedToMe;
}

class PendingSummaryRepository {
  const PendingSummaryRepository(this._dio);

  final Dio _dio;

  Future<PendingSummary> fetch() => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movement-documents/pending-signatures/summary',
    );
    return PendingSummary.fromJson(ApiResponse.object(response));
  });
}

final pendingSummaryRepositoryProvider = Provider<PendingSummaryRepository>(
  (ref) => PendingSummaryRepository(ref.watch(dioProvider)),
);

/// Cada cuánto se consultan los pendientes con la app en primer plano.
const pendingSummaryPollInterval = Duration(seconds: 60);

/// Resumen para los avisos visuales. Depende del usuario (teléfonos
/// compartidos). Un fallo no molesta: se conserva el último valor.
class PendingSummaryNotifier extends Notifier<PendingSummary> {
  @override
  PendingSummary build() {
    final userId = ref.watch(currentUserProvider.select((user) => user?.id));
    if (userId == null) return const PendingSummary();
    final timer = Timer.periodic(pendingSummaryPollInterval, (_) {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
        unawaited(refresh());
      }
    });
    ref.onDispose(timer.cancel);
    unawaited(Future.microtask(refresh));
    return const PendingSummary();
  }

  Future<void> refresh() async {
    if (!ref.mounted) return;
    try {
      final summary = await ref.read(pendingSummaryRepositoryProvider).fetch();
      if (ref.mounted) state = summary;
    } on ApiException {
      // Se conserva el valor anterior.
    }
  }
}

final NotifierProvider<PendingSummaryNotifier, PendingSummary>
pendingSummaryProvider =
    NotifierProvider.autoDispose<PendingSummaryNotifier, PendingSummary>(
      PendingSummaryNotifier.new,
    );
