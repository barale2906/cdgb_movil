import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/purchasing/application/expense_supplier.dart';
import 'package:sga_bojanini/features/purchasing/data/expense_orders_repository.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Alta de un proveedor de gastos sin salir de la orden; devuelve su id.
class ExpenseSupplierPage extends ConsumerStatefulWidget {
  const ExpenseSupplierPage({super.key});

  static const path = '/purchasing/expense-supplier/new';

  @override
  ConsumerState<ExpenseSupplierPage> createState() =>
      _ExpenseSupplierPageState();
}

class _ExpenseSupplierPageState extends ConsumerState<ExpenseSupplierPage> {
  final _name = TextEditingController();
  final _taxId = TextEditingController();
  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _name,
      _taxId,
      _contact,
      _phone,
      _email,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final supplier = await ref
        .read(expenseSupplierActionsProvider.notifier)
        .create(
          ExpenseSupplierDraft(
            name: _name.text.trim(),
            taxId: blankToNull(_taxId.text),
            contactName: blankToNull(_contact.text),
            phone: blankToNull(_phone.text),
            email: blankToNull(_email.text),
            notes: blankToNull(_notes.text),
          ),
        );
    if (supplier == null || !mounted) return;
    AppSnackbar.show(context, l10n.supplierCreated);
    context.pop(supplier.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(expenseSupplierActionsProvider);
    return FormPage(
      title: l10n.expenseSupplierNew,
      builder: (_) => WriteForm(
        submission: submission,
        submitLabel: l10n.supplierCreate,
        timeoutWarning: l10n.writeMaybeSaved,
        onSubmit: _save,
        children: [
          TextFormField(
            controller: _name,
            maxLength: 255,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.fieldName,
              errorText: submission.fieldError('name'),
            ),
            validator: requiredText(l10n),
          ),
          TextFormField(
            controller: _taxId,
            maxLength: 50,
            decoration: InputDecoration(
              labelText: l10n.supplierTaxId,
              errorText: submission.fieldError('tax_id'),
            ),
          ),
          LabeledTextField(
            label: l10n.supplierContact,
            controller: _contact,
            maxLength: 255,
            textCapitalization: TextCapitalization.words,
          ),
          LabeledTextField(
            label: l10n.supplierPhone,
            controller: _phone,
            maxLength: 50,
            keyboardType: TextInputType.phone,
          ),
          TextFormField(
            controller: _email,
            maxLength: 255,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.supplierEmail,
              errorText: submission.fieldError('email'),
            ),
            validator: optionalEmail(l10n),
          ),
          LabeledTextField(
            label: l10n.supplierNotes,
            controller: _notes,
            maxLength: 500,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}
