const String catalogCreatePermission = 'activos_catalogos.crear';
const String catalogEditPermission = 'activos_catalogos.editar';
const String catalogDeletePermission = 'activos_catalogos.eliminar';
const String assetExportPermission = 'activos.exportar';

/// Rutas de los catálogos y las etiquetas de activos.
abstract final class AssetCatalogPaths {
  static const _base = '/assets/catalogs';

  /// Etiquetas de los activos filtrados (el filtro viaja como `extra`).
  static const labels = '/assets/labels';

  static const newCategory = '$_base/categories/new';
  static const newSite = '$_base/sites/new';

  static String editCategory(int id) => '$_base/categories/$id/edit';

  static String editSite(int id) => '$_base/sites/$id/edit';

  static String newPlace(int siteId) => '$_base/sites/$siteId/places/new';

  static String editPlace(int siteId, int placeId) =>
      '$_base/sites/$siteId/places/$placeId/edit';
}
