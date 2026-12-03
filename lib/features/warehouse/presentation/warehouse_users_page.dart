import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Quiénes tienen acceso explícito a un almacén (consulta).
class WarehouseUsersPage extends ConsumerWidget {
  const WarehouseUsersPage({required this.warehouseId, super.key});

  final int warehouseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final users = ref.watch(warehouseUsersProvider(warehouseId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.warehouseUsersTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: users.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(warehouseUsersProvider(warehouseId)),
                ),
                data: (items) => items.isEmpty
                    ? EmptyState(
                        icon: Icons.group_off_outlined,
                        message: l10n.warehouseUsersEmpty,
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(
                          warehouseUsersProvider(warehouseId).future,
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: items.length,
                          itemBuilder: (_, index) => _UserCard(items[index]),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard(this.user);

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = user.roles.map((role) => role.name).join(', ');
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person_outline),
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            if (roles.isNotEmpty) Text(roles),
            if (!user.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.error),
          ],
        ),
      ),
    );
  }
}
