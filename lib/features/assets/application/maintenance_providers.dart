import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show FutureProviderFamily, NotifierProviderFamily;
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/paging/paged_notifier.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/assets/application/assets_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_repository.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_requests.dart';

class MaintenanceListNotifier extends PagedNotifier<AssetMaintenance> {
  MaintenanceListNotifier(this.query);

  final MaintenanceQuery query;

  @override
  Future<PagedList<AssetMaintenance>> fetchPage(int page) =>
      ref.read(maintenanceRepositoryProvider).list(query, page: page);
}

final NotifierProviderFamily<
  MaintenanceListNotifier,
  PagedState<AssetMaintenance>,
  MaintenanceQuery
>
maintenanceListProvider = NotifierProvider.autoDispose
    .family<
      MaintenanceListNotifier,
      PagedState<AssetMaintenance>,
      MaintenanceQuery
    >(MaintenanceListNotifier.new);

final FutureProviderFamily<AssetMaintenance, int> maintenanceDetailProvider =
    FutureProvider.autoDispose.family<AssetMaintenance, int>(
      (ref, id) => ref.watch(maintenanceRepositoryProvider).get(id),
    );

/// Órdenes e historial de un activo (pestaña de la ficha).
final FutureProviderFamily<List<AssetMaintenance>, int>
assetMaintenancesProvider = FutureProvider.autoDispose
    .family<List<AssetMaintenance>, int>(
      (ref, assetId) =>
          ref.watch(maintenanceRepositoryProvider).forAsset(assetId),
    );

final FutureProviderFamily<List<MaintenancePlan>, int>
maintenancePlansProvider = FutureProvider.autoDispose
    .family<List<MaintenancePlan>, int>(
      (ref, assetId) => ref.watch(maintenanceRepositoryProvider).plans(assetId),
    );

final FutureProviderFamily<Uint8List, int> maintenanceReportProvider =
    FutureProvider.autoDispose.family<Uint8List, int>(
      (ref, id) => ref.watch(maintenanceRepositoryProvider).report(id),
    );

/// Escrituras de mantenimientos y planes: botón
/// bloqueado en vuelo, nunca se reintentan; tras un timeout se vuelve a
/// consultar antes de repetir.
class MaintenanceActions extends SubmissionNotifier {
  MaintenanceRepository get _repository =>
      ref.read(maintenanceRepositoryProvider);

  Future<bool> start(int id) => _change(id, () => _repository.start(id));

  Future<bool> complete(int id, CompleteMaintenanceRequest request) =>
      _change(id, () => _repository.complete(id, request));

  Future<bool> cancel(int id, String reason) =>
      _change(id, () => _repository.cancel(id, reason));

  /// Programa un mantenimiento puntual; devuelve `true` si el servidor lo creó.
  Future<bool> schedule(int assetId, ScheduleMaintenanceRequest request) =>
      _change(
        null,
        () => _repository.schedule(assetId, request),
        assetId: assetId,
      );

  Future<bool> reschedule(int id, DateTime date, {String? reportedFailure}) =>
      _change(
        id,
        () =>
            _repository.reschedule(id, date, reportedFailure: reportedFailure),
      );

  Future<bool> createPlan(int assetId, MaintenancePlanRequest request) =>
      _changePlan(
        assetId,
        () => run(() => _repository.createPlan(assetId, request)),
      );

  Future<bool> updatePlan(
    int assetId,
    int planId,
    MaintenancePlanRequest request,
  ) => _changePlan(
    assetId,
    () => run(() => _repository.updatePlan(planId, request)),
  );

  Future<bool> deletePlan(int assetId, int planId) =>
      _changePlan(assetId, () => run(() => _repository.deletePlan(planId)));

  /// Un plan crea, mueve o cancela órdenes: se refrescan también las listas.
  Future<bool> _changePlan(
    int assetId,
    Future<bool> Function() action,
  ) async {
    final done = await action();
    if (done && ref.mounted) _refresh(assetId);
    return done;
  }

  Future<bool> _change(
    int? id,
    Future<AssetMaintenance> Function() action, {
    int? assetId,
  }) async {
    final maintenance = await runValue(action);
    if (!ref.mounted) return maintenance != null;
    if (id != null) ref.invalidate(maintenanceDetailProvider(id));
    final affectedAsset = maintenance?.asset?.id ?? assetId;
    if (affectedAsset != null) {
      _refresh(affectedAsset);
    } else {
      // Sin respuesta no se sabe qué activo cambió: se refrescan todos.
      ref
        ..invalidate(assetMaintenancesProvider)
        ..invalidate(maintenancePlansProvider)
        ..invalidate(maintenanceListProvider);
    }
    return maintenance != null;
  }

  void _refresh(int assetId) => ref
    ..invalidate(assetMaintenancesProvider(assetId))
    ..invalidate(maintenancePlansProvider(assetId))
    ..invalidate(maintenanceListProvider)
    ..invalidate(assetDetailProvider(assetId))
    ..invalidate(assetMovementsProvider(assetId))
    ..invalidate(assetListProvider)
    ..invalidate(assetStatisticsProvider);
}

final NotifierProvider<MaintenanceActions, SubmissionState>
maintenanceActionsProvider =
    NotifierProvider.autoDispose<MaintenanceActions, SubmissionState>(
      MaintenanceActions.new,
    );
