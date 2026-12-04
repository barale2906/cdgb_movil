import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/clinical_pickers.dart';
import 'package:sga_bojanini/features/catalog/presentation/category_terms_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_form_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/terms_form_page.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Escritura de proveedores y de lo que suministran.
List<GoRoute> supplierRoutes(Ref ref) {
  final supplier = '${SupplierPaths.suppliers}/:id';
  final edit = requiresAll(ref, supplierEditPermissions);

  return [
    GoRoute(
      path: SupplierPaths.pickProduct,
      builder: (context, _) => ProductPickerPage(
        title: AppLocalizations.of(context).termsChooseProduct,
      ),
    ),
    GoRoute(
      path: SupplierPaths.newSupplier,
      redirect: requires(ref, supplierCreatePermission),
      builder: (_, _) => const SupplierFormPage(),
    ),
    GoRoute(
      path: '$supplier/edit',
      redirect: edit,
      builder: (_, state) => SupplierFormPage(supplierId: routeId(state)),
    ),
    GoRoute(
      path: '$supplier/variants/new',
      redirect: edit,
      builder: (_, state) => TermsFormPage(supplierId: routeId(state)),
    ),
    GoRoute(
      path: '$supplier/variants/:variantId/edit',
      redirect: edit,
      builder: (_, state) => TermsFormPage(
        supplierId: routeId(state),
        variantId: int.parse(state.pathParameters['variantId']!),
      ),
    ),
    GoRoute(
      path: '$supplier/by-category',
      redirect: edit,
      builder: (_, state) => CategoryTermsPage(supplierId: routeId(state)),
    ),
    GoRoute(
      path: '$supplier/by-category/remove',
      redirect: edit,
      builder: (_, state) =>
          CategoryTermsPage(supplierId: routeId(state), removing: true),
    ),
  ];
}
