import 'package:sga_bojanini/core/navigation/app_section.dart';

/// Rutas de productos, variantes y registros sanitarios.
abstract final class ProductPaths {
  static final String products = '${AppSection.catalog.path}/products';
  static final String newProduct = '$products/new';
  static final String pickComponent = '${AppSection.catalog.path}/pick-simple';

  static String detail(int id) => '$products/$id';
  static String edit(int id) => '$products/$id/edit';
  static String barcode(int productId) => '$products/$productId/barcode';
  static String kitRecipe(int productId) => '$products/$productId/recipe';
  static String pickPresentation(int productId) =>
      '$products/$productId/pick-presentation';
  static String newVariant(int productId) =>
      '$products/$productId/variants/new';
  static String editVariant(int productId, int variantId) =>
      '$products/$productId/variants/$variantId/edit';
  static String newRegistration(int productId, int variantId) =>
      '$products/$productId/variants/$variantId/registrations/new';
  static String editRegistration(int productId, int variantId, int id) =>
      '$products/$productId/variants/$variantId/registrations/$id/edit';
}

const productCreatePermission = 'generic-products.crear';
const productEditPermission = 'generic-products.editar';
const productDeletePermission = 'generic-products.eliminar';
const productBarcodePermission = 'generic-products.barcode';
const List<String> productEditPermissions = [
  productEditPermission,
  'generic-products.ver',
];
const variantCreatePermission = 'product-variants.crear';
const variantEditPermission = 'product-variants.editar';
const variantDeletePermission = 'product-variants.eliminar';
