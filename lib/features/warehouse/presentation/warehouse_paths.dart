import 'package:sga_bojanini/core/navigation/app_section.dart';

/// Rutas de la sección de almacenes.
abstract final class WarehousePaths {
  static final String list = AppSection.warehouses.path;
  static final String newWarehouse = '$list/new';

  static String detail(int id) => '$list/$id';
  static String edit(int id) => '${detail(id)}/edit';
  static String users(int id) => '${detail(id)}/users';
  static String newZone(int id) => '${detail(id)}/zones/new';
  static String editZone(int id, int zoneId) =>
      '${detail(id)}/zones/$zoneId/edit';
  static String newLocation(int id, int zoneId) =>
      '${detail(id)}/zones/$zoneId/locations/new';
  static String editLocation(int id, int locationId) =>
      '${detail(id)}/locations/$locationId/edit';
}

const List<String> editWarehousePermissions = [
  'almacenes.editar',
  'almacenes.ver',
];
const List<String> editZonePermissions = ['zonas.editar', 'zonas.ver'];
const List<String> editLocationPermissions = [
  'ubicaciones.editar',
  'ubicaciones.ver',
];
