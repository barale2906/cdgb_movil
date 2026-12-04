import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

String supplierTypeLabel(AppLocalizations l10n, SupplierType type) =>
    switch (type) {
      SupplierType.inventory => l10n.supplierTypeInventory,
      SupplierType.expense => l10n.supplierTypeExpense,
      SupplierType.both => l10n.supplierTypeBoth,
    };

/// Un tipo desconocido se trata como «ambos», el valor por defecto.
SupplierType supplierTypeOf(String? value) =>
    SupplierType.values.asNameMap()[value] ?? SupplierType.both;
