import 'package:sga_bojanini/core/navigation/app_section.dart';
import 'package:sga_bojanini/features/admin/data/user_repository.dart';

/// Rutas de usuarios y roles.
abstract final class AdminPaths {
  static final String _base = AppSection.admin.path;
  static final String users = '$_base/users';
  static final String roles = '$_base/roles';
  static final String newUser = '$users/new';
  static final String newRole = '$roles/new';

  static String editUser(int id) => '$users/$id/edit';
  static String editRole(int id) => '$roles/$id/edit';
  static String assignment(int userId, AssignmentKind kind) =>
      '$users/$userId/${kind.name}';
}

const userViewPermission = 'usuarios.ver';
const userCreatePermission = 'usuarios.crear';
const userEditPermission = 'usuarios.editar';
const userDeletePermission = 'usuarios.eliminar';
const roleCreatePermission = 'roles.crear';
const roleEditPermission = 'roles.editar';
const roleDeletePermission = 'roles.eliminar';

/// El acceso total depende de este rol: no se renombra ni se elimina.
const superAdminRole = 'super_administrador';

/// Permisos para asignar cada recurso: el de asignar y el de listarlo.
List<String> assignmentPermissions(AssignmentKind kind) => switch (kind) {
  AssignmentKind.warehouses => const ['almacenes.asignar', 'almacenes.ver'],
  AssignmentKind.sensors => const ['sensores.asignar', 'sensores.ver'],
};
