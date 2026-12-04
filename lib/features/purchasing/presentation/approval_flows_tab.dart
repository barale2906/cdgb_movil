import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/purchasing/application/approval_flows.dart';
import 'package:sga_bojanini/features/purchasing/presentation/approval_flow_card.dart';
import 'package:sga_bojanini/features/purchasing/presentation/approval_flow_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Quién aprueba las órdenes de compra y desde qué monto.
class ApprovalFlowsTab extends ConsumerWidget {
  const ApprovalFlowsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    // Para elegir quién aprueba hace falta leer los roles.
    final canCreate =
        permissions.can(approvalManagePermission) &&
        permissions.can(roleViewPermission);
    final flows = ref.watch(approvalFlowsProvider);
    return Scaffold(
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: l10n.approvalNew,
              onPressed: () =>
                  unawaited(context.push(ApprovalFlowPaths.newFlow)),
              icon: const Icon(Icons.add),
              label: Text(l10n.approvalNew),
            )
          : null,
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: flows.when(
              skipLoadingOnReload: true,
              loading: () => const SkeletonList(),
              error: (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(approvalFlowsProvider),
              ),
              data: (items) => RefreshIndicator(
                onRefresh: () => ref.refresh(approvalFlowsProvider.future),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.fabClearance,
                  ),
                  children: [
                    if (items.isEmpty)
                      EmptyState(
                        icon: Icons.approval_outlined,
                        message: l10n.approvalEmpty,
                      )
                    else
                      for (final flow in items) ApprovalFlowCard(flow: flow),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
