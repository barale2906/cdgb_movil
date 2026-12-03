import 'package:sga_bojanini/core/navigation/app_section.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';

/// Rutas de las listas de referencia del catálogo.
abstract final class CatalogSettingsPaths {
  static final String settings = '${AppSection.catalog.path}/settings';

  static String segment(CatalogKind kind) => kind.name;

  static String newRecord(CatalogKind kind) => '$settings/${segment(kind)}/new';

  static String edit(CatalogKind kind, int id) =>
      '$settings/${segment(kind)}/$id/edit';
}

const catalogViewPermission = 'generic-products.ver';
const catalogCreatePermission = 'generic-products.crear';
const catalogDeletePermission = 'generic-products.eliminar';
const List<String> catalogEditPermissions = [
  'generic-products.editar',
  catalogViewPermission,
];
