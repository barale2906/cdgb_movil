/// Rutas de la sección de monitoreo.
abstract final class SensorPaths {
  static const newSensor = '/monitoring/sensors/new';

  static String detail(int id) => '/monitoring/sensors/$id';
  static String edit(int id) => '${detail(id)}/edit';
  static String calibrations(int id) => '${detail(id)}/calibrations';
  static String newCalibration(int id) => '${calibrations(id)}/new';
  static String control(int id) => '${detail(id)}/control';
  static String alertRules(int id) => '${detail(id)}/alert-rules';
}

/// Permisos para registrar un equipo: además del propio, elegir su zona.
const createSensorPermissions = [
  'sensores.crear',
  'zonas.ver',
  'almacenes.ver',
];

const editSensorPermissions = ['sensores.editar', 'zonas.ver', 'almacenes.ver'];
