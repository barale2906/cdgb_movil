import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/catalog/supplier_providers.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/purchasing/data/expense_orders_repository.dart';

/// Alta de un proveedor de gastos. La lista se recarga también tras un error,
/// para ver si quedó creado antes de repetir.
class ExpenseSupplierActions extends SubmissionNotifier {
  Future<Supplier?> create(ExpenseSupplierDraft draft) async {
    if (state.isSubmitting) return null;
    final supplier = await runValue(
      () => ref.read(expenseOrdersRepositoryProvider).createSupplier(draft),
    );
    if (ref.mounted) ref.invalidate(supplierSearchProvider);
    return supplier;
  }
}

final NotifierProvider<ExpenseSupplierActions, SubmissionState>
expenseSupplierActionsProvider =
    NotifierProvider.autoDispose<ExpenseSupplierActions, SubmissionState>(
      ExpenseSupplierActions.new,
    );
