import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/features/warehouse/presentation/location_form_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_detail_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_form_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_paths.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_users_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/zone_form_page.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Almacenes: alta, detalle, edición, usuarios, zonas y ubicaciones.
List<GoRoute> warehouseRoutes(Ref ref) {
  int param(GoRouterState state, String name) =>
      int.parse(state.pathParameters[name]!);

  return [
    // Antes que `:id` para que «new» no se lea como un id.
    GoRoute(
      path: WarehousePaths.newWarehouse,
      redirect: requires(ref, 'almacenes.crear'),
      builder: (_, _) => const WarehouseFormPage(),
    ),
    GoRoute(
      path: '${WarehousePaths.list}/:id',
      builder: (_, state) => WarehouseDetailPage(warehouseId: routeId(state)),
      routes: [
        GoRoute(
          path: 'edit',
          redirect: requiresAll(ref, editWarehousePermissions),
          builder: (_, state) => WarehouseFormPage(warehouseId: routeId(state)),
        ),
        GoRoute(
          path: 'users',
          redirect: requires(ref, 'almacenes.asignar'),
          builder: (_, state) =>
              WarehouseUsersPage(warehouseId: routeId(state)),
        ),
        GoRoute(
          path: 'zones/new',
          redirect: requires(ref, 'zonas.crear'),
          builder: (_, state) => ZoneFormPage(warehouseId: routeId(state)),
        ),
        GoRoute(
          path: 'zones/:zoneId/edit',
          redirect: requiresAll(ref, editZonePermissions),
          builder: (_, state) => ZoneFormPage(
            warehouseId: routeId(state),
            zoneId: param(state, 'zoneId'),
          ),
        ),
        GoRoute(
          path: 'zones/:zoneId/locations/new',
          redirect: requires(ref, 'ubicaciones.crear'),
          builder: (_, state) => LocationFormPage(
            warehouseId: routeId(state),
            zoneId: param(state, 'zoneId'),
          ),
        ),
        GoRoute(
          path: 'locations/:locationId/edit',
          redirect: requiresAll(ref, editLocationPermissions),
          builder: (_, state) => LocationFormPage(
            warehouseId: routeId(state),
            locationId: param(state, 'locationId'),
          ),
        ),
      ],
    ),
  ];
}
