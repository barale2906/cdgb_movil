import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/features/monitoring/presentation/alert_rules_page.dart';
import 'package:sga_bojanini/features/monitoring/presentation/calibration_upload_page.dart';
import 'package:sga_bojanini/features/monitoring/presentation/calibrations_page.dart';
import 'package:sga_bojanini/features/monitoring/presentation/control_chart_page.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_detail_page.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_form_page.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_paths.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_users_page.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Monitoreo: equipos (alta y edición), detalle, calibraciones, control
/// estadístico y reglas de alerta.
List<GoRoute> monitoringRoutes(Ref ref) {
  return [
    // Antes que `:id` para que «new» no se lea como un id.
    GoRoute(
      path: SensorPaths.newSensor,
      redirect: requiresAll(ref, createSensorPermissions),
      builder: (_, _) => const SensorFormPage(),
    ),
    GoRoute(
      path: '/monitoring/sensors/:id',
      builder: (_, state) => SensorDetailPage(sensorId: routeId(state)),
      routes: [
        GoRoute(
          path: 'edit',
          redirect: requiresAll(ref, editSensorPermissions),
          builder: (_, state) => SensorFormPage(sensorId: routeId(state)),
        ),
        GoRoute(
          path: 'users',
          redirect: requiresAll(ref, sensorUsersPermissions),
          builder: (_, state) => SensorUsersPage(sensorId: routeId(state)),
        ),
        GoRoute(
          path: 'calibrations',
          builder: (_, state) => CalibrationsPage(sensorId: routeId(state)),
          routes: [
            GoRoute(
              path: 'new',
              redirect: requires(ref, 'sensores.editar'),
              builder: (_, state) =>
                  CalibrationUploadPage(sensorId: routeId(state)),
            ),
          ],
        ),
        GoRoute(
          path: 'control',
          redirect: requires(ref, 'lecturas.ver'),
          builder: (_, state) => ControlChartPage(sensorId: routeId(state)),
        ),
        GoRoute(
          path: 'alert-rules',
          redirect: requires(ref, 'reglas_alerta.ver'),
          builder: (_, state) => AlertRulesPage(sensorId: routeId(state)),
        ),
      ],
    ),
  ];
}
