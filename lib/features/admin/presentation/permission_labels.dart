import 'package:sga_bojanini/features/admin/data/role_admin_repository.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Nombre legible de un rol: `jefe_almacen` → «Jefe almacen».
String roleLabel(String name) {
  final words = name.replaceAll('_', ' ').trim();
  return words.isEmpty
      ? words
      : '${words[0].toUpperCase()}${words.substring(1)}';
}

/// Nombre del módulo de un permiso.
String moduleLabel(AppLocalizations l10n, String module) =>
    l10n.permissionModule(module.replaceAll('-', '_'));

/// Nombre de la acción de un permiso.
String actionLabel(AppLocalizations l10n, SystemPermission permission) =>
    l10n.permissionAction(permission.action);
