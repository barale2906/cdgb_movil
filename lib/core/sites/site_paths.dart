const String siteCreatePermission = 'sedes.crear';
const String siteEditPermission = 'sedes.editar';
const String siteDeletePermission = 'sedes.eliminar';

/// Con cualquiera de estos se ofrece la gestión de sedes.
const List<String> manageSitePermissions = [
  siteCreatePermission,
  siteEditPermission,
  siteDeletePermission,
];

/// Consultar sedes: quien ve almacenes o activos también las necesita.
const List<String> viewSitePermissions = [
  'sedes.ver',
  'almacenes.ver',
  'activos.ver',
];

/// Rutas de la gestión de sedes.
abstract final class SitePaths {
  static const list = '/sites';
  static const newSite = '$list/new';

  static String edit(int id) => '$list/$id/edit';
}
