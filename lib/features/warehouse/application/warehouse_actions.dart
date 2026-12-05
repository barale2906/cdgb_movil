import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_capacity_provider.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/warehouse/zone_repository.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_admin_repository.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';

/// Altas, cambios y bajas de almacenes, zonas y ubicaciones. Se recarga
/// siempre, también tras un error o un timeout, para ver qué quedó guardado
/// antes de repetir.
class WarehouseActions extends SubmissionNotifier {
  WarehouseAdminRepository get _repository =>
      ref.read(warehouseAdminRepositoryProvider);

  /// Devuelve el almacén creado, o `null` si no se pudo.
  Future<WarehouseSummary?> createWarehouse(WarehouseDraft draft) async {
    if (state.isSubmitting) return null;
    final created = await runValue(() => _repository.createWarehouse(draft));
    if (ref.mounted) _reloadWarehouses();
    return created;
  }

  Future<bool> updateWarehouse(int id, WarehouseDraft draft) async {
    final done = await _write(() => _repository.updateWarehouse(id, draft));
    if (ref.mounted) {
      _reloadWarehouses();
      ref.invalidate(warehouseCapacityProvider(id));
    }
    return done;
  }

  Future<bool> deleteWarehouse(int id) async {
    final done = await _write(() => _repository.deleteWarehouse(id));
    if (ref.mounted) {
      _reloadWarehouses();
      // Eliminado ya no tiene capacidad que consultar.
      if (!done) ref.invalidate(warehouseCapacityProvider(id));
    }
    return done;
  }

  /// Crea la zona (sin [id]) o la actualiza.
  Future<bool> saveZone(int warehouseId, ZoneDraft draft, {int? id}) =>
      _writeStructure(
        warehouseId,
        () => id == null
            ? _repository.createZone(draft)
            : _repository.updateZone(id, draft),
      );

  Future<bool> deleteZone(int warehouseId, int id) =>
      _writeStructure(warehouseId, () => _repository.deleteZone(id));

  /// Crea la ubicación (sin [id]) o la actualiza.
  Future<bool> saveLocation(int warehouseId, LocationDraft draft, {int? id}) =>
      _writeStructure(
        warehouseId,
        () => id == null
            ? _repository.createLocation(draft)
            : _repository.updateLocation(id, draft),
      );

  Future<bool> deleteLocation(int warehouseId, int id) =>
      _writeStructure(warehouseId, () => _repository.deleteLocation(id));

  Future<bool> _writeStructure(
    int warehouseId,
    Future<void> Function() action,
  ) async {
    final done = await _write(action);
    if (ref.mounted) {
      ref
        ..invalidate(warehouseCapacityProvider(warehouseId))
        ..invalidate(zonesProvider)
        ..invalidate(zoneByIdProvider)
        ..invalidate(locationByIdProvider);
    }
    return done;
  }

  Future<bool> _write(Future<void> Function() action) async =>
      !state.isSubmitting && await run(action);

  void _reloadWarehouses() => ref
    ..invalidate(warehousesProvider)
    ..invalidate(activeWarehouseProvider)
    ..invalidate(warehouseByIdProvider);
}

final NotifierProvider<WarehouseActions, SubmissionState>
warehouseActionsProvider =
    NotifierProvider.autoDispose<WarehouseActions, SubmissionState>(
      WarehouseActions.new,
    );
