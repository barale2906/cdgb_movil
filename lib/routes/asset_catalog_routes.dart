import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_category_form_page.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_place_form_page.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_site_form_page.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Altas y ediciones de categorías, sedes y sitios de activos.
List<GoRoute> assetCatalogRoutes(Ref ref) => [
  GoRoute(
    path: AssetCatalogPaths.newCategory,
    redirect: requires(ref, catalogCreatePermission),
    builder: (_, _) => const AssetCategoryFormPage(),
  ),
  GoRoute(
    path: '/assets/catalogs/categories/:id/edit',
    redirect: requires(ref, catalogEditPermission),
    builder: (_, state) => AssetCategoryFormPage(categoryId: routeId(state)),
  ),
  GoRoute(
    path: AssetCatalogPaths.newSite,
    redirect: requires(ref, catalogCreatePermission),
    builder: (_, _) => const AssetSiteFormPage(),
  ),
  GoRoute(
    path: '/assets/catalogs/sites/:id/edit',
    redirect: requires(ref, catalogEditPermission),
    builder: (_, state) => AssetSiteFormPage(siteId: routeId(state)),
  ),
  GoRoute(
    path: '/assets/catalogs/sites/:id/places/new',
    redirect: requires(ref, catalogCreatePermission),
    builder: (_, state) => AssetPlaceFormPage(siteId: routeId(state)),
  ),
  GoRoute(
    path: '/assets/catalogs/sites/:id/places/:placeId/edit',
    redirect: requires(ref, catalogEditPermission),
    builder: (_, state) => AssetPlaceFormPage(
      siteId: routeId(state),
      placeId: int.parse(state.pathParameters['placeId']!),
    ),
  ),
];
