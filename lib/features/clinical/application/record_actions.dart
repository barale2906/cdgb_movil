import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/clinical/application/clinical_providers.dart';
import 'package:sga_bojanini/features/clinical/data/clinical_repository.dart';
import 'package:sga_bojanini/features/clinical/data/record_changes.dart';

/// Corregir o eliminar un registro de procedimiento. Son escrituras: el botón
/// se bloquea en vuelo y no se repiten solas; tras un timeout se vuelven a
/// consultar las listas por si sí se aplicaron.
class RecordActions extends SubmissionNotifier {
  Future<bool> delete(int id) => _write(
    id,
    (repository) => repository.deleteRecord(id),
  );

  Future<bool> save(int id, RecordChanges changes) => _write(
    id,
    (repository) => repository.updateRecord(id, changes),
  );

  Future<bool> _write(
    int id,
    Future<void> Function(ClinicalRepository repository) action,
  ) async {
    if (state.isSubmitting) return false;
    final done = await run(
      () => action(ref.read(clinicalRepositoryProvider)),
    );
    final error = state.error;
    final timedOut =
        error is NetworkException && error.kind == NetworkFailureKind.timeout;
    if (done || timedOut) {
      ref
        ..invalidate(procedureRecordsProvider)
        ..invalidate(patientHistoryProvider)
        ..invalidate(procedureRecordProvider(id));
    }
    return done;
  }
}

final NotifierProvider<RecordActions, SubmissionState> recordActionsProvider =
    NotifierProvider.autoDispose<RecordActions, SubmissionState>(
      RecordActions.new,
    );
