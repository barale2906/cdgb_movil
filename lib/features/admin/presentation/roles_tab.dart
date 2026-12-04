import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_paths.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_write.dart';
import 'package:sga_bojanini/features/admin/presentation/permission_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Roles del sistema.
class RolesTab extends ConsumerWidget {
  const RolesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final roles = ref.watch(rolesProvider);
    final canCreate = ref.watch(
      permissionServiceProvider.select((p) => p.can(roleCreatePermission)),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => unawaited(context.push(AdminPaths.newRole)),
              icon: const Icon(Icons.add),
              label: Text(l10n.roleNew),
            )
          : null,
      body: roles.when(
        skipLoadingOnReload: true,
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(rolesProvider),
        ),
        data: (items) => items.isEmpty
            ? EmptyState(icon: Icons.shield_outlined, message: l10n.rolesEmpty)
            : RefreshIndicator(
                onRefresh: () => ref.refresh(rolesProvider.future),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSizes.minTouchTarget + AppSpacing.xl,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) =>
                      _RoleCard(role: items[index]),
                ),
              ),
      ),
    );
  }
}

class _RoleCard extends ConsumerWidget {
  const _RoleCard({required this.role});

  final Role role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canEdit = permissions.can(roleEditPermission);
    final canDelete =
        permissions.can(roleDeletePermission) && role.name != superAdminRole;
    final name = roleLabel(role.name);
    void edit() => unawaited(context.push(AdminPaths.editRole(role.id)));
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(name),
        subtitle: Text(
          l10n.roleSummary(role.permissions.length, role.usersCount),
        ),
        onTap: canEdit ? edit : null,
        trailing: ActionMenu(
          tooltip: l10n.recordOptions(name),
          enabled: !ref.watch(adminActionsProvider).isSubmitting,
          actions: [
            if (canEdit) (label: l10n.recordEdit, run: edit),
            if (canDelete)
              (
                label: l10n.recordDelete,
                run: () => confirmAdminDelete(
                  context,
                  ref,
                  title: l10n.roleDelete,
                  message: l10n.roleDeleteConfirm(name),
                  done: l10n.roleDeleted,
                  delete: (actions) => actions.roles((r) => r.delete(role.id)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
