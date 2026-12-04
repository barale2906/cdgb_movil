import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/features/admin/data/user_repository.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_paths.dart';
import 'package:sga_bojanini/features/admin/presentation/assignment_page.dart';
import 'package:sga_bojanini/features/admin/presentation/role_form_page.dart';
import 'package:sga_bojanini/features/admin/presentation/user_form_page.dart';
import 'package:sga_bojanini/routes/route_guards.dart';

/// Usuarios y roles (la lista es la sección `/admin`).
List<GoRoute> adminRoutes(Ref ref) => [
  GoRoute(
    path: AdminPaths.newUser,
    redirect: requires(ref, userCreatePermission),
    builder: (_, _) => const UserFormPage(),
  ),
  GoRoute(
    path: '${AdminPaths.users}/:id/edit',
    redirect: requiresAll(ref, const [userViewPermission, userEditPermission]),
    builder: (_, state) => UserFormPage(userId: routeId(state)),
  ),
  for (final kind in AssignmentKind.values)
    GoRoute(
      path: '${AdminPaths.users}/:id/${kind.name}',
      redirect: requiresAll(ref, [
        userViewPermission,
        ...assignmentPermissions(kind),
      ]),
      builder: (_, state) => AssignmentPage(userId: routeId(state), kind: kind),
    ),
  GoRoute(
    path: AdminPaths.newRole,
    redirect: requiresAll(ref, const [
      roleViewPermission,
      roleCreatePermission,
    ]),
    builder: (_, _) => const RoleFormPage(),
  ),
  GoRoute(
    path: '${AdminPaths.roles}/:id/edit',
    redirect: requiresAll(ref, const [roleViewPermission, roleEditPermission]),
    builder: (_, state) => RoleFormPage(roleId: routeId(state)),
  ),
];
