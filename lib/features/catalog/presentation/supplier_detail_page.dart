import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/catalog/supplier_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_menu.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_type_labels.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_variants_section.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

class SupplierDetailPage extends ConsumerWidget {
  const SupplierDetailPage({required this.supplierId, super.key});

  final int supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final supplier = ref.watch(supplierDetailProvider(supplierId));

    return Scaffold(
      appBar: AppBar(
        title: Text(supplier.value?.name ?? l10n.supplierDetailTitle),
        actions: [
          if (supplier.value case final data?) SupplierMenu(supplier: data),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: supplier.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(supplierDetailProvider(supplierId)),
                ),
                data: (data) => RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(supplierDetailProvider(supplierId).future),
                  child: _Content(supplier: data),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.supplier});

  final Supplier supplier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = supplierTypeOf(supplier.supplierType);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            StatusChip(
              label: supplierTypeLabel(l10n, type),
              kind: type == SupplierType.expense
                  ? StatusKind.special
                  : StatusKind.info,
            ),
            if (!supplier.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.error),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        InfoRow(label: l10n.supplierTaxId, value: supplier.taxId, mono: true),
        InfoRow(label: l10n.supplierContact, value: supplier.contactName),
        InfoRow(label: l10n.supplierPhone, value: supplier.phone),
        InfoRow(label: l10n.supplierEmail, value: supplier.email),
        InfoRow(label: l10n.supplierAddress, value: supplier.address),
        InfoRow(label: l10n.supplierNotes, value: supplier.notes),
        if (type != SupplierType.expense) ...[
          const SizedBox(height: AppSpacing.md),
          SupplierVariantsSection(supplierId: supplier.id),
        ],
      ],
    );
  }
}
