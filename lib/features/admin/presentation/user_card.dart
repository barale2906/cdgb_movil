import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/auth/session_controller.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/data/user_repository.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_paths.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_write.dart';
import 'package:sga_bojanini/features/admin/presentation/permission_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Un usuario con sus roles y las acciones permitidas sobre él.
class UserCard extends ConsumerWidget {
  const UserCard({required this.user, super.key});

  final AuthUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final isMe = ref.watch(currentUserProvider.select((u) => u?.id)) == user.id;
    final roles = user.roles.map((r) => roleLabel(r.name)).join(', ');
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            Text(roles.isEmpty ? l10n.userNoRoles : roles),
            if (!user.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.info),
          ],
        ),
        trailing: ActionMenu(
          tooltip: l10n.recordOptions(user.name),
          enabled: !ref.watch(adminActionsProvider).isSubmitting,
          actions: [
            if (permissions.can(userEditPermission))
              (
                label: l10n.recordEdit,
                run: () => context.push(AdminPaths.editUser(user.id)),
              ),
            for (final kind in AssignmentKind.values)
              if (permissions.canAll(assignmentPermissions(kind)))
                (
                  label: switch (kind) {
                    AssignmentKind.warehouses => l10n.userWarehouses,
                    AssignmentKind.sensors => l10n.userSensors,
                  },
                  run: () => context.push(AdminPaths.assignment(user.id, kind)),
                ),
            if (permissions.can(userDeletePermission) && !isMe)
              (
                label: l10n.recordDelete,
                run: () => confirmAdminDelete(
                  context,
                  ref,
                  title: l10n.userDelete,
                  message: l10n.userDeleteConfirm(user.name),
                  done: l10n.userDeleted,
                  delete: (actions) => actions.users((r) => r.delete(user.id)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
