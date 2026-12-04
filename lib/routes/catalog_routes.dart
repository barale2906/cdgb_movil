import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/category_form_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/classification_form_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/presentation_form_page.dart';
import 'package:sga_bojanini/features/catalog/presentation/unit_form_page.dart';
import 'package:sga_bojanini/routes/product_routes.dart';
import 'package:sga_bojanini/routes/route_guards.dart';
import 'package:sga_bojanini/routes/supplier_routes.dart';

/// Rutas del catálogo: productos y listas de referencia.
List<GoRoute> catalogRoutes(Ref ref) {
  Widget form(CatalogKind kind, int? id) => switch (kind) {
    CatalogKind.categories => CategoryFormPage(categoryId: id),
    CatalogKind.units => UnitFormPage(unitId: id),
    CatalogKind.classifications => ClassificationFormPage(classificationId: id),
    CatalogKind.presentations => PresentationFormPage(presentationId: id),
  };

  return [
    ...productRoutes(ref),
    ...supplierRoutes(ref),
    GoRoute(
      path: CatalogSettingsPaths.settings,
      redirect: requires(ref, catalogViewPermission),
      builder: (_, _) => const CatalogSettingsPage(),
    ),
    for (final kind in CatalogKind.values) ...[
      GoRoute(
        path: CatalogSettingsPaths.newRecord(kind),
        redirect: requires(ref, catalogCreatePermission),
        builder: (_, _) => form(kind, null),
      ),
      GoRoute(
        path:
            '${CatalogSettingsPaths.settings}/'
            '${CatalogSettingsPaths.segment(kind)}/:id/edit',
        redirect: requiresAll(ref, catalogEditPermissions),
        builder: (_, state) => form(kind, routeId(state)),
      ),
    ],
  ];
}
