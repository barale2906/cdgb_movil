import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_centers_providers.dart';
import 'package:sga_bojanini/features/cost_centers/data/medical_service_node.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_write.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Tarifas de un procedimiento.
class PricesPage extends ConsumerWidget {
  const PricesPage({required this.procedureId, super.key});

  final int procedureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = procedurePricesProvider(procedureId);
    final prices = ref.watch(provider);
    final tree = ref.watch(fullServiceTreeProvider).value ?? const [];
    final name = findService(tree, procedureId)?.name;
    final canCreate = ref.watch(
      permissionServiceProvider.select((p) => p.can(priceCreatePermission)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.servicePrices)),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(
                context.push(CostCenterPaths.newPrice(procedureId)),
              ),
              icon: const Icon(Icons.add),
              label: Text(l10n.priceNew),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            if (name != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  l10n.servicePricesTitle(name),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            Expanded(
              child: prices.when(
                skipLoadingOnReload: true,
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(provider),
                ),
                data: (items) => items.isEmpty
                    ? EmptyState(
                        icon: Icons.payments_outlined,
                        message: l10n.servicePricesEmpty,
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(provider.future),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            0,
                            AppSpacing.md,
                            AppSizes.minTouchTarget + AppSpacing.xl,
                          ),
                          children: [
                            for (final price in items)
                              _PriceCard(
                                procedureId: procedureId,
                                price: price,
                              ),
                          ],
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

class _PriceCard extends ConsumerWidget {
  const _PriceCard({required this.procedureId, required this.price});

  final int procedureId;
  final ProcedurePrice price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final from = price.effectiveFrom;
    final until = price.effectiveTo;
    final amount = price.unitPrice == null
        ? '-'
        : AppFormat.cop(price.unitPrice!);
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(amount),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                if (from != null) l10n.servicePriceFrom(AppFormat.date(from)),
                if (until != null)
                  l10n.servicePriceUntil(AppFormat.date(until)),
              ].join(' '),
            ),
            if (price.notes case final notes?) Text(notes),
            if (price.isCurrentlyValid)
              StatusChip(
                label: l10n.servicePriceCurrent,
                kind: StatusKind.success,
                icon: Icons.check_circle_outline,
              )
            else if (!price.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.info),
          ],
        ),
        trailing: ActionMenu(
          tooltip: l10n.recordOptions(amount),
          enabled: !ref.watch(costCenterActionsProvider).isSubmitting,
          actions: [
            if (permissions.can(priceEditPermission))
              (
                label: l10n.recordEdit,
                run: () => context.push(
                  CostCenterPaths.editPrice(procedureId, price.id),
                ),
              ),
            if (permissions.can(priceDeletePermission))
              (
                label: l10n.recordDelete,
                run: () => confirmCostCenterDelete(
                  context,
                  ref,
                  title: l10n.priceDelete,
                  message: l10n.costCenterDeleteConfirm(amount),
                  done: l10n.priceDeleted,
                  delete: (repository) =>
                      repository.deletePrice(procedureId, price.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
