import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/users/user_repository.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_repository.dart';

/// Usuarios del sistema y cuáles tienen acceso a un equipo.
typedef SensorUsers = ({List<AuthUser> all, Set<int> assigned});

final FutureProviderFamily<SensorUsers, int> sensorUsersProvider =
    FutureProvider.autoDispose.family<SensorUsers, int>((ref, sensorId) async {
      final users = ref.watch(userRepositoryProvider);
      final monitoring = ref.watch(monitoringRepositoryProvider);
      final (all, assigned) = await (
        users.all(),
        monitoring.sensorUserIds(sensorId),
      ).wait;
      return (all: all, assigned: assigned);
    });

/// Cambia quién accede a un equipo. La API solo asigna equipos a un usuario,
/// así que se actualiza uno por uno, en orden y sin reintentos; tras un error
/// se vuelve a consultar para ver qué quedó.
class SensorUsersController extends SubmissionNotifier {
  Future<bool> save(
    int sensorId, {
    required Set<int> grant,
    required Set<int> revoke,
  }) async {
    if (state.isSubmitting) return false;
    final repository = ref.read(userRepositoryProvider);
    final done = await run(() async {
      for (final userId in [...grant, ...revoke]) {
        final current = await repository.assigned(
          userId,
          AssignmentKind.sensors,
        );
        final ids = {for (final sensor in current) sensor.id};
        grant.contains(userId) ? ids.add(sensorId) : ids.remove(sensorId);
        await repository.assign(
          userId,
          AssignmentKind.sensors,
          ids.toList()..sort(),
        );
      }
    });
    if (ref.mounted) ref.invalidate(sensorUsersProvider(sensorId));
    return done;
  }
}

final NotifierProvider<SensorUsersController, SubmissionState>
sensorUsersControllerProvider =
    NotifierProvider.autoDispose<SensorUsersController, SubmissionState>(
      SensorUsersController.new,
    );
