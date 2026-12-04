import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/core/widgets/inline_error.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/application/supplier_admin.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_variant.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Productos (variantes) que suministra el proveedor.
class SupplierVariantsSection extends ConsumerWidget {
  const SupplierVariantsSection({required this.supplierId, super.key});

  final int supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canEdit = permissions.canAll(supplierEditPermissions);
    // Para elegir el producto hace falta leer el catálogo.
    final canAssign = canEdit && permissions.can('generic-products.ver');
    final variants = ref.watch(supplierVariantsProvider(supplierId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          l10n.supplierProducts,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        ...variants.when(
          skipLoadingOnReload: true,
          loading: () => [const LinearProgressIndicator()],
          error: (error, _) => [
            InlineError(
              error: error,
              onRetry: () =>
                  ref.invalidate(supplierVariantsProvider(supplierId)),
            ),
          ],
          data: (items) => [
            if (items.isEmpty) Text(l10n.supplierNoProducts),
            for (final item in items)
              _VariantTile(
                supplierId: supplierId,
                variant: item,
                canEdit: canEdit,
              ),
          ],
        ),
        if (canAssign)
          OutlinedButton.icon(
            onPressed: () => context.push(SupplierPaths.assign(supplierId)),
            icon: const Icon(Icons.add),
            label: Text(l10n.supplierAssignProduct),
          ),
      ],
    );
  }
}

class _VariantTile extends ConsumerWidget {
  const _VariantTile({
    required this.supplierId,
    required this.variant,
    required this.canEdit,
  });

  final int supplierId;
  final SupplierVariant variant;
  final bool canEdit;

  Future<void> _remove(BuildContext context, WidgetRef ref, String name) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.termsRemove,
      message: l10n.termsRemoveConfirm(name),
      confirmLabel: l10n.termsRemove,
      write: () => ref
          .read(supplierActionsProvider.notifier)
          .remove(supplierId, variant.id),
      error: () => ref.read(supplierActionsProvider).error,
      done: l10n.termsRemoved,
      timeoutWarning: l10n.writeMaybeSaved,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(supplierActionsProvider).isSubmitting;
    final terms = variant.pivot;
    final name = [
      variant.generic?.name ?? l10n.notAvailable,
      ?variant.labBrand,
    ].join(' · ');
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                AppFormat.cop(terms.unitPrice ?? 0),
                l10n.termsLeadTimeValue(terms.leadTimeDays),
                ?terms.supplierSku,
              ].join(' · '),
            ),
            if (terms.isPreferred)
              StatusChip(
                label: l10n.termsPreferredShort,
                kind: StatusKind.info,
              ),
          ],
        ),
        trailing: ActionMenu(
          tooltip: l10n.recordOptions(name),
          enabled: !busy,
          actions: [
            if (canEdit) ...[
              (
                label: l10n.recordEdit,
                run: () => context.push(
                  SupplierPaths.editTerms(supplierId, variant.id),
                ),
              ),
              (label: l10n.termsRemove, run: () => _remove(context, ref, name)),
            ],
          ],
        ),
      ),
    );
  }
}
