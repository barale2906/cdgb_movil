import 'package:sga_bojanini/core/navigation/app_section.dart';

/// Rutas de proveedores y de lo que suministran.
abstract final class SupplierPaths {
  static final String suppliers = '${AppSection.catalog.path}/suppliers';
  static final String newSupplier = '$suppliers/new';
  static final String pickProduct = '${AppSection.catalog.path}/pick-product';

  static String detail(int id) => '$suppliers/$id';
  static String edit(int id) => '$suppliers/$id/edit';
  static String assign(int id) => '$suppliers/$id/variants/new';
  static String editTerms(int id, int variantId) =>
      '$suppliers/$id/variants/$variantId/edit';
  static String assignCategory(int id) => '$suppliers/$id/by-category';
  static String removeCategory(int id) => '$suppliers/$id/by-category/remove';
}

const supplierViewPermission = 'proveedores.ver';
const supplierCreatePermission = 'proveedores.crear';
const supplierEditPermission = 'proveedores.editar';
const supplierDeletePermission = 'proveedores.eliminar';
const List<String> supplierEditPermissions = [
  supplierEditPermission,
  supplierViewPermission,
];
