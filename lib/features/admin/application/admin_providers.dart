import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show FutureProviderFamily, NotifierProviderFamily;
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/paging/paged_notifier.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/admin/data/role_admin_repository.dart';
import 'package:sga_bojanini/features/admin/data/user_repository.dart';

/// Permiso que convierte a un usuario en aprobador de descuentos.
const discountApproverPermission = 'ordenes_servicio.aprobar';

class UserListNotifier extends PagedNotifier<AuthUser> {
  UserListNotifier(this.query);

  final UsersQuery query;

  @override
  Future<PagedList<AuthUser>> fetchPage(int page) =>
      ref.read(userRepositoryProvider).page(query, page: page);
}

final NotifierProviderFamily<UserListNotifier, PagedState<AuthUser>, UsersQuery>
userListProvider = NotifierProvider.autoDispose
    .family<UserListNotifier, PagedState<AuthUser>, UsersQuery>(
      UserListNotifier.new,
    );

final FutureProviderFamily<AuthUser, int> userProvider = FutureProvider
    .autoDispose
    .family<AuthUser, int>(
      (ref, id) => ref.watch(userRepositoryProvider).user(id),
    );

/// Usuarios que pueden aprobar descuentos de órdenes de servicio.
final FutureProvider<List<AuthUser>> discountApproversProvider =
    FutureProvider.autoDispose<List<AuthUser>>((ref) async {
      final users = await ref.watch(userRepositoryProvider).all();
      return users
          .where((u) => u.permissions.contains(discountApproverPermission))
          .toList();
    });

/// Lo que se puede asignar y lo que el usuario ya tiene.
@immutable
class Assignment {
  const Assignment({required this.available, required this.assigned});

  final List<NamedRef> available;

  /// Incluye lo que quien administra no ve: se conserva al guardar.
  final Set<int> assigned;
}

typedef AssignmentKey = ({int userId, AssignmentKind kind});

final FutureProviderFamily<Assignment, AssignmentKey> assignmentProvider =
    FutureProvider.autoDispose.family<Assignment, AssignmentKey>((
      ref,
      key,
    ) async {
      final repository = ref.watch(userRepositoryProvider);
      final (available, assigned) = await (
        repository.assignable(key.kind),
        repository.assigned(key.userId, key.kind),
      ).wait;
      return Assignment(
        available: available,
        assigned: {for (final item in assigned) item.id},
      );
    });

final FutureProvider<PermissionGroups> permissionGroupsProvider =
    FutureProvider.autoDispose<PermissionGroups>(
      (ref) => ref.watch(roleAdminRepositoryProvider).permissions(),
    );

/// Escrituras de usuarios y roles. Las listas se recargan también tras un
/// error, para ver qué quedó antes de repetir.
class AdminActions extends SubmissionNotifier {
  Future<bool> users(Future<void> Function(UserRepository r) action) =>
      _write(() => action(ref.read(userRepositoryProvider)));

  Future<bool> roles(Future<void> Function(RoleAdminRepository r) action) =>
      _write(() => action(ref.read(roleAdminRepositoryProvider)));

  Future<bool> _write(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    final done = await run(action);
    if (ref.mounted) {
      ref
        ..invalidate(userListProvider)
        ..invalidate(userProvider)
        ..invalidate(discountApproversProvider)
        ..invalidate(assignmentProvider)
        ..invalidate(rolesProvider);
    }
    return done;
  }
}

final NotifierProvider<AdminActions, SubmissionState> adminActionsProvider =
    NotifierProvider.autoDispose<AdminActions, SubmissionState>(
      AdminActions.new,
    );
