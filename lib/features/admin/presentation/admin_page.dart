import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/admin/presentation/approvers_tab.dart';
import 'package:sga_bojanini/features/admin/presentation/roles_tab.dart';
import 'package:sga_bojanini/features/admin/presentation/users_tab.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Administración: usuarios, roles y quién aprueba descuentos.
class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canSeeRoles = ref.watch(
      permissionServiceProvider.select((p) => p.can(roleViewPermission)),
    );
    final tabs = <(String, Widget)>[
      (l10n.adminTabUsers, const UsersTab()),
      if (canSeeRoles) (l10n.adminTabRoles, const RolesTab()),
      (l10n.adminTabApprovers, const ApproversTab()),
    ];
    return DefaultTabController(
      key: ValueKey(tabs.length),
      length: tabs.length,
      child: Column(
        children: [
          Material(
            color: AppColors.surface,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              tabs: [for (final tab in tabs) Tab(text: tab.$1)],
            ),
          ),
          Expanded(
            child: TabBarView(children: [for (final tab in tabs) tab.$2]),
          ),
        ],
      ),
    );
  }
}
