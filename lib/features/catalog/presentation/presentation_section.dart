import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/core/widgets/inline_error.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Presentaciones (empaques) asignadas a un producto simple.
class PresentationSection extends ConsumerWidget {
  const PresentationSection({required this.productId, super.key});

  final int productId;

  Future<void> _attach(
    BuildContext context,
    WidgetRef ref,
    int presentationId, {
    required bool isPurchaseDefault,
    required String done,
  }) async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(productActionsProvider.notifier)
        .attachPresentation(
          productId,
          presentationId,
          isPurchaseDefault: isPurchaseDefault,
        );
    if (!context.mounted) return;
    if (saved) {
      AppSnackbar.show(context, done);
    } else {
      showWriteError(
        context,
        ref,
        error: ref.read(productActionsProvider).error,
        timeoutWarning: l10n.writeMaybeSaved,
      );
    }
  }

  Future<void> _assign(
    BuildContext context,
    WidgetRef ref, {
    required bool isFirst,
  }) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await context.push<ProductPresentation>(
      ProductPaths.pickPresentation(productId),
    );
    if (chosen == null || !context.mounted) return;
    await _attach(
      context,
      ref,
      chosen.id,
      // La primera queda como la de compra.
      isPurchaseDefault: isFirst,
      done: l10n.presentationAssigned,
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    ProductPresentation item,
  ) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.presentationRemove,
      message: l10n.presentationRemoveConfirm(item.name),
      confirmLabel: l10n.presentationRemove,
      write: () => ref
          .read(productActionsProvider.notifier)
          .detachPresentation(productId, item.id),
      error: () => ref.read(productActionsProvider).error,
      done: l10n.presentationRemoved,
      timeoutWarning: l10n.writeMaybeSaved,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(
      permissionServiceProvider.select((p) => p.can(productEditPermission)),
    );
    final busy = ref.watch(productActionsProvider).isSubmitting;
    final assigned = ref.watch(presentationsProvider(productId));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.productPresentations,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          ...assigned.when(
            skipLoadingOnReload: true,
            loading: () => [const LinearProgressIndicator()],
            error: (error, _) => [
              InlineError(
                error: error,
                onRetry: () => ref.invalidate(presentationsProvider(productId)),
              ),
            ],
            data: (items) => [
              if (items.isEmpty) Text(l10n.productNoPresentations),
              for (final item in items)
                Card(
                  child: ListTile(
                    minTileHeight: AppSizes.minTouchTarget,
                    title: Text(item.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.presentationFactorValue(
                            AppFormat.decimal(item.factorToBase ?? 0),
                          ),
                        ),
                        if (item.isPurchaseDefault)
                          StatusChip(
                            label: l10n.presentationForPurchase,
                            kind: StatusKind.info,
                          ),
                      ],
                    ),
                    trailing: ActionMenu(
                      tooltip: l10n.recordOptions(item.name),
                      enabled: !busy,
                      actions: [
                        if (canEdit && !item.isPurchaseDefault)
                          (
                            label: l10n.presentationUseForPurchase,
                            run: () => _attach(
                              context,
                              ref,
                              item.id,
                              isPurchaseDefault: true,
                              done: l10n.presentationPurchaseSet,
                            ),
                          ),
                        if (canEdit)
                          (
                            label: l10n.presentationRemove,
                            run: () => _remove(context, ref, item),
                          ),
                      ],
                    ),
                  ),
                ),
              if (canEdit)
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => _assign(context, ref, isFirst: items.isEmpty),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.productAssignPresentation),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
