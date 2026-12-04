/// Rutas de la sección de monitoreo.
abstract final class SensorPaths {
  static const newSensor = '/monitoring/sensors/new';

  static String detail(int id) => '/monitoring/sensors/$id';
  static String edit(int id) => '${detail(id)}/edit';
  static String calibrations(int id) => '${detail(id)}/calibrations';
  static String newCalibration(int id) => '${calibrations(id)}/new';
  static String control(int id) => '${detail(id)}/control';
  static String alertRules(int id) => '${detail(id)}/alert-rules';
  static String users(int id) => '${detail(id)}/users';
}

/// Permisos para registrar un equipo: además del propio, elegir su zona.
const createSensorPermissions = [
  'sensores.crear',
  'zonas.ver',
  'almacenes.ver',
];

/// Permisos para decidir quién accede a un equipo.
const sensorUsersPermissions = [
  'sensores.asignar',
  'sensores.ver',
  'usuarios.ver',
];

const editSensorPermissions = ['sensores.editar', 'zonas.ver', 'almacenes.ver'];
