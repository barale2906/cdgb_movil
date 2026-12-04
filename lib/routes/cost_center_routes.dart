import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_form_page.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/price_form_page.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/prices_page.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/service_form_page.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/template_form_page.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Administración de centros de costo, servicios, tarifas y plantillas (la
/// lista es la sección `/cost-centers`).
List<GoRoute> costCenterRoutes(Ref ref) => [
  GoRoute(
    path: CostCenterPaths.newCenter,
    redirect: requires(ref, costCenterCreatePermission),
    builder: (_, _) => const CostCenterFormPage(),
  ),
  GoRoute(
    path: '${CostCenterPaths.centers}/:id/edit',
    redirect: requiresAll(ref, const [
      costCenterViewPermission,
      costCenterEditPermission,
    ]),
    builder: (_, state) => CostCenterFormPage(centerId: routeId(state)),
  ),
  GoRoute(
    path: CostCenterPaths.newService,
    redirect: requiresAll(ref, const [
      serviceViewPermission,
      serviceCreatePermission,
    ]),
    builder: (_, state) => ServiceFormPage(
      parentId: int.tryParse(state.uri.queryParameters['parent'] ?? ''),
    ),
  ),
  GoRoute(
    path: '${CostCenterPaths.services}/:id/edit',
    redirect: requiresAll(ref, const [
      serviceViewPermission,
      serviceEditPermission,
    ]),
    builder: (_, state) => ServiceFormPage(serviceId: routeId(state)),
  ),
  GoRoute(
    path: '${CostCenterPaths.procedures}/:id/prices',
    redirect: requiresAll(ref, const [
      serviceViewPermission,
      priceViewPermission,
    ]),
    builder: (_, state) => PricesPage(procedureId: routeId(state)),
    routes: [
      GoRoute(
        path: 'new',
        redirect: requires(ref, priceCreatePermission),
        builder: (_, state) => PriceFormPage(procedureId: routeId(state)),
      ),
      GoRoute(
        path: ':priceId/edit',
        redirect: requires(ref, priceEditPermission),
        builder: (_, state) => PriceFormPage(
          procedureId: routeId(state),
          priceId: int.parse(state.pathParameters['priceId']!),
        ),
      ),
    ],
  ),
  GoRoute(
    path: CostCenterPaths.newTemplate,
    redirect: requiresAll(ref, const [
      serviceViewPermission,
      templateCreatePermission,
    ]),
    builder: (_, _) => const TemplateFormPage(),
  ),
  GoRoute(
    path: '${CostCenterPaths.templates}/:id/edit',
    redirect: requiresAll(ref, const [
      templateViewPermission,
      templateEditPermission,
    ]),
    builder: (_, state) => TemplateFormPage(templateId: routeId(state)),
  ),
];
