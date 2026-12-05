import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';

/// Estado de un formulario que escribe en el servidor.
@immutable
class SubmissionState {
  const SubmissionState({this.isSubmitting = false, this.error});

  final bool isSubmitting;
  final ApiException? error;

  /// Mensaje del servidor para el campo [field] (422), si lo hay.
  String? fieldError(String field) => switch (error) {
    final ValidationException invalid => invalid.firstErrorFor(field),
    _ => null,
  };

  /// Primer mensaje del servidor (422) en cualquier campo que empiece por
  /// [prefix], p. ej. los de un elemento de una lista (`zones.0.`).
  String? firstErrorUnder(String prefix) => switch (error) {
    final ValidationException invalid =>
      invalid.errors.entries
          .where((entry) => entry.key.startsWith(prefix))
          .expand((entry) => entry.value)
          .firstOrNull,
    _ => null,
  };
}

/// Base de los controladores de formularios: bloquea envíos simultáneos y
/// **nunca reintenta** (la API no tiene idempotencia, CLAUDE.md §5).
abstract class SubmissionNotifier extends Notifier<SubmissionState> {
  @override
  SubmissionState build() => const SubmissionState();

  /// Ejecuta [action]; devuelve `true` si terminó sin [ApiException].
  @protected
  Future<bool> run(Future<void> Function() action) async =>
      await runValue(() async {
        await action();
        return true;
      }) ??
      false;

  /// Como [run], pero devuelve el resultado de [action] (o `null` si falló
  /// o ya había un envío en curso).
  @protected
  Future<T?> runValue<T extends Object>(
    Future<T> Function() action,
  ) async {
    if (state.isSubmitting) return null;
    state = const SubmissionState(isSubmitting: true);
    try {
      final result = await action();
      if (ref.mounted) state = const SubmissionState();
      return result;
    } on ApiException catch (error) {
      if (ref.mounted) state = SubmissionState(error: error);
      return null;
    }
  }
}
