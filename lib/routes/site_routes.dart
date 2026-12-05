import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/sites/site_paths.dart';
import 'package:sga_bojanini/features/sites/presentation/site_form_page.dart';
import 'package:sga_bojanini/features/sites/presentation/sites_page.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Gestión de sedes.
List<GoRoute> siteRoutes(Ref ref) => [
  GoRoute(
    path: SitePaths.list,
    redirect: requiresAny(ref, viewSitePermissions),
    builder: (_, _) => const SitesPage(),
  ),
  GoRoute(
    path: SitePaths.newSite,
    redirect: requires(ref, siteCreatePermission),
    builder: (_, _) => const SiteFormPage(),
  ),
  GoRoute(
    path: '${SitePaths.list}/:id/edit',
    redirect: requires(ref, siteEditPermission),
    builder: (_, state) => SiteFormPage(siteId: routeId(state)),
  ),
];
