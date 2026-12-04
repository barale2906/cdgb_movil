import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/presentation/user_form.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [userId]) o editar un usuario.
class UserFormPage extends ConsumerWidget {
  const UserFormPage({super.key, this.userId});

  final int? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = userId;
    final user = id == null ? null : ref.watch(userProvider(id));
    final canSeeRoles = ref.watch(
      permissionServiceProvider.select((p) => p.can(roleViewPermission)),
    );
    final roles = canSeeRoles ? ref.watch(rolesProvider) : null;
    return FormPage(
      title: id == null ? l10n.userNew : l10n.userEditTitle,
      sources: [?user, ?roles],
      onRetry: () => ref
        ..invalidate(userProvider)
        ..invalidate(rolesProvider),
      builder: (_) => UserForm(user: user?.value, roles: roles?.value),
    );
  }
}
