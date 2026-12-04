import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/catalog/supplier_providers.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/supplier_admin.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_type_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [supplierId]) o editar un proveedor.
class SupplierFormPage extends ConsumerWidget {
  const SupplierFormPage({super.key, this.supplierId});

  final int? supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = supplierId;
    final current = id == null ? null : ref.watch(supplierDetailProvider(id));
    return FormPage(
      title: id == null ? l10n.supplierNew : l10n.supplierEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(supplierDetailProvider),
      builder: (_) => _SupplierForm(supplier: current?.value),
    );
  }
}

class _SupplierForm extends ConsumerStatefulWidget {
  const _SupplierForm({this.supplier});

  final Supplier? supplier;

  @override
  ConsumerState<_SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends ConsumerState<_SupplierForm> {
  late final _name = TextEditingController(text: widget.supplier?.name);
  late final _taxId = TextEditingController(text: widget.supplier?.taxId);
  late final _contact = TextEditingController(
    text: widget.supplier?.contactName,
  );
  late final _phone = TextEditingController(text: widget.supplier?.phone);
  late final _email = TextEditingController(text: widget.supplier?.email);
  late final _address = TextEditingController(text: widget.supplier?.address);
  late final _notes = TextEditingController(text: widget.supplier?.notes);
  late SupplierType _type = supplierTypeOf(widget.supplier?.supplierType);
  late bool _active = widget.supplier?.isActive ?? true;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _taxId,
      _contact,
      _phone,
      _email,
      _address,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.supplier?.id;
    final saved = await ref
        .read(supplierActionsProvider.notifier)
        .saveSupplier(
          SupplierDraft(
            name: _name.text.trim(),
            type: _type,
            taxId: blankToNull(_taxId.text),
            contactName: blankToNull(_contact.text),
            phone: blankToNull(_phone.text),
            email: blankToNull(_email.text),
            address: blankToNull(_address.text),
            notes: blankToNull(_notes.text),
            isActive: id == null ? null : _active,
          ),
          id: id,
        );
    if (saved == null || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.supplierCreated : l10n.supplierUpdated,
    );
    if (id == null) {
      context.pushReplacement(SupplierPaths.detail(saved));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(supplierActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.supplier == null
          ? l10n.supplierCreate
          : l10n.actionSave,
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
        OptionDropdown<SupplierType>(
          label: l10n.supplierType,
          options: {
            for (final type in SupplierType.values)
              type: supplierTypeLabel(l10n, type),
          },
          value: _type,
          onChanged: (value) => setState(() => _type = value ?? _type),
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
          label: l10n.supplierAddress,
          controller: _address,
          maxLines: 2,
        ),
        LabeledTextField(
          label: l10n.supplierNotes,
          controller: _notes,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
        if (widget.supplier != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.supplierActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}
