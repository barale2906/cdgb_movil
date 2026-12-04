import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/clinical_pickers.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/barcode_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/kit_recipe_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/presentation_picker_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_form_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/registration_form_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/variant_form_page.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Escritura de productos, variantes y registros sanitarios.
List<GoRoute> productRoutes(Ref ref) {
  int param(GoRouterState state, String name) =>
      int.parse(state.pathParameters[name]!);
  final variants = '${ProductPaths.products}/:id/variants';
  final registrations = '$variants/:variantId/registrations';

  return [
    GoRoute(
      path: ProductPaths.pickComponent,
      builder: (context, _) => ProductPickerPage(
        title: AppLocalizations.of(context).kitChooseComponent,
        provider: simpleProductSearchProvider,
      ),
    ),
    GoRoute(
      path: ProductPaths.newProduct,
      redirect: requires(ref, productCreatePermission),
      builder: (_, _) => const ProductFormPage(),
    ),
    GoRoute(
      path: '${ProductPaths.products}/:id/edit',
      redirect: requiresAll(ref, productEditPermissions),
      builder: (_, state) => ProductFormPage(productId: routeId(state)),
    ),
    GoRoute(
      path: '${ProductPaths.products}/:id/barcode',
      redirect: requires(ref, productBarcodePermission),
      builder: (_, state) => BarcodePage(productId: routeId(state)),
    ),
    GoRoute(
      path: '${ProductPaths.products}/:id/recipe',
      redirect: requires(ref, productEditPermission),
      builder: (_, state) => KitRecipePage(productId: routeId(state)),
    ),
    GoRoute(
      path: '${ProductPaths.products}/:id/pick-presentation',
      redirect: requires(ref, productEditPermission),
      builder: (_, state) => PresentationPickerPage(productId: routeId(state)),
    ),
    GoRoute(
      path: '$variants/new',
      redirect: requires(ref, variantCreatePermission),
      builder: (_, state) => VariantFormPage(productId: routeId(state)),
    ),
    GoRoute(
      path: '$variants/:variantId/edit',
      redirect: requires(ref, variantEditPermission),
      builder: (_, state) => VariantFormPage(
        productId: routeId(state),
        variantId: param(state, 'variantId'),
      ),
    ),
    GoRoute(
      path: '$registrations/new',
      redirect: requires(ref, productEditPermission),
      builder: (_, state) => RegistrationFormPage(
        productId: routeId(state),
        variantId: param(state, 'variantId'),
      ),
    ),
    GoRoute(
      path: '$registrations/:registrationId/edit',
      redirect: requires(ref, productEditPermission),
      builder: (_, state) => RegistrationFormPage(
        productId: routeId(state),
        variantId: param(state, 'variantId'),
        registrationId: param(state, 'registrationId'),
      ),
    ),
  ];
}
