import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/router/redirect.dart';
import 'package:sga_bojanini/core/signing/pending_signatures.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/choice_filter_bar.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/pending_signatures_alert.dart';
import 'package:sga_bojanini/features/inventory/application/pending_providers.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/features/inventory/presentation/inventory_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Pendientes de firma: los que el usuario debe recibir y, con `stock.ver`,
/// los de sus almacenes del más antiguo al más reciente.
class PendingSignaturesPage extends ConsumerStatefulWidget {
  const PendingSignaturesPage({super.key});

  @override
  ConsumerState<PendingSignaturesPage> createState() =>
      _PendingSignaturesPageState();
}

class _PendingSignaturesPageState extends ConsumerState<PendingSignaturesPage> {
  PendingLevel _level = PendingLevel.all;

  /// Distancia al final (px) a la que se pide la página siguiente.
  static const _loadMoreThreshold = 300.0;

  Future<void> _refresh({required bool seesWarehouses}) async {
    unawaited(ref.read(pendingSummaryProvider.notifier).refresh());
    if (seesWarehouses) {
      await ref.read(pendingListProvider(_level).notifier).refresh();
    }
    ref.invalidate(assignedToMeProvider);
    await ref.read(assignedToMeProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final seesWarehouses = ref.watch(
      permissionServiceProvider.select((p) => p.can('stock.ver')),
    );
    final assigned = ref.watch(assignedToMeProvider);
    final pending = seesWarehouses
        ? ref.watch(pendingListProvider(_level))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pendingTitle),
        // Al abrirla desde un aviso push no hay pantalla anterior.
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(seesWarehouses: seesWarehouses),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scroll) {
                    if (pending != null &&
                        scroll.metrics.extentAfter < _loadMoreThreshold) {
                      unawaited(
                        ref
                            .read(pendingListProvider(_level).notifier)
                            .loadMore(),
                      );
                    }
                    return false;
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      const PendingSignaturesBanner(
                        showAction: false,
                        padding: EdgeInsets.only(bottom: AppSpacing.md),
                      ),
                      Text(l10n.pendingMine, style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      ...assigned.when(
                        loading: () => [const LinearProgressIndicator()],
                        error: (error, _) => [
                          ErrorState(
                            error: error,
                            onRetry: () => ref.invalidate(assignedToMeProvider),
                          ),
                        ],
                        data: (documents) => [
                          if (documents.isEmpty)
                            Text(l10n.pendingMineEmpty)
                          else
                            for (final document in documents)
                              PendingTile(
                                document: document,
                                onTap: () => unawaited(
                                  context.push(
                                    '${Routes.pendingSignatures}/${document.id}',
                                  ),
                                ),
                              ),
                        ],
                      ),
                      if (pending != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.pendingWarehouses,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ChoiceFilterBar<PendingLevel>(
                          options: {
                            PendingLevel.all: l10n.documentFilterAll,
                            PendingLevel.warning: l10n.pendingFilterWarning,
                            PendingLevel.overdue: l10n.pendingFilterOverdue,
                          },
                          selected: _level,
                          onSelected: (value) => setState(() => _level = value),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (pending.isInitialLoading)
                          const LinearProgressIndicator()
                        else if (pending.isInitialError &&
                            pending.error != null)
                          ErrorState(
                            error: pending.error!,
                            onRetry: () => unawaited(
                              ref
                                  .read(pendingListProvider(_level).notifier)
                                  .retry(),
                            ),
                          )
                        else if (pending.items.isEmpty)
                          EmptyState(
                            icon: Icons.task_alt,
                            message: l10n.pendingEmpty,
                          )
                        else ...[
                          for (final document in pending.items)
                            PendingTile(
                              document: document,
                              onTap: () => unawaited(
                                context.push(
                                  '/inventory/documents/${document.id}',
                                ),
                              ),
                            ),
                          if (pending.hasMore)
                            BojaniButton(
                              label: l10n.pendingLoadMore,
                              kind: BojaniButtonKind.tertiary,
                              onPressed: () => unawaited(
                                ref
                                    .read(pendingListProvider(_level).notifier)
                                    .loadMore(),
                              ),
                            ),
                        ],
                      ],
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

class PendingTile extends StatelessWidget {
  const PendingTile({required this.document, required this.onTap, super.key});

  final MovementDocument document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final created = document.createdAt;
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(document.documentNumber),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                movementTypeLabel(l10n, document.documentType),
                document.warehouseName,
              ].whereType<String>().join(' · '),
            ),
            if (created != null) Text(AppFormat.date(created)),
            if (document.userName case final author?)
              Text(l10n.pendingRegisteredBy(author)),
            if (document.assignedReceiverName case final receiver?)
              Text(l10n.pendingReceiver(receiver)),
            const SizedBox(height: AppSpacing.xs),
            PendingAgeChip(document: document),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
