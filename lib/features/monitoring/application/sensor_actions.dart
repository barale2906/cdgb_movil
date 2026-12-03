import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_repository.dart';
import 'package:sga_bojanini/features/monitoring/data/sensor_requests.dart';

/// Crear, editar y desactivar equipos, y cargar o retirar certificados.
/// Escrituras: botón bloqueado en vuelo y nunca se reintentan solas; las
/// listas se recargan siempre, también tras un error o un timeout, para ver
/// qué quedó guardado antes de repetir.
class SensorActions extends SubmissionNotifier {
  MonitoringRepository get _repository =>
      ref.read(monitoringRepositoryProvider);

  /// Crea el equipo (sin [sensorId]) o lo actualiza.
  Future<bool> save(
    SensorDraft draft, {
    int? sensorId,
    CalibrationDraft? certificate,
  }) => _write(
    () => sensorId == null
        ? _repository.createSensor(draft, certificate: certificate)
        : _repository.updateSensor(sensorId, draft),
  );

  Future<bool> deactivate(int sensorId) =>
      _write(() => _repository.deactivateSensor(sensorId));

  Future<bool> uploadCalibration(int sensorId, CalibrationDraft draft) =>
      _write(
        () => _repository.uploadCalibration(sensorId, draft),
        calibrationsOf: sensorId,
      );

  Future<bool> deleteCalibration(int sensorId, int certificateId) => _write(
    () => _repository.deleteCalibration(certificateId),
    calibrationsOf: sensorId,
  );

  Future<bool> _write(
    Future<void> Function() action, {
    int? calibrationsOf,
  }) async {
    if (state.isSubmitting) return false;
    final done = await run(action);
    if (ref.mounted) {
      // También el equipo suelto: si su pantalla está tapada, al volver no
      // debe invalidarse en pleno repintado por la lista de la que depende.
      ref
        ..invalidate(sensorsProvider)
        ..invalidate(sensorProvider);
      if (calibrationsOf != null) {
        ref.invalidate(calibrationsProvider(calibrationsOf));
      }
    }
    return done;
  }
}

final NotifierProvider<SensorActions, SubmissionState> sensorActionsProvider =
    NotifierProvider.autoDispose<SensorActions, SubmissionState>(
      SensorActions.new,
    );
