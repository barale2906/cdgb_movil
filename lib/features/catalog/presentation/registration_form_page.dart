import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [registrationId]) o editar un registro sanitario de una
/// variante.
class RegistrationFormPage extends ConsumerWidget {
  const RegistrationFormPage({
    required this.productId,
    required this.variantId,
    super.key,
    this.registrationId,
  });

  final int productId;
  final int variantId;
  final int? registrationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final product = ref.watch(productDetailProvider(productId));
    return FormPage(
      title: registrationId == null
          ? l10n.registrationNew
          : l10n.registrationEditTitle,
      sources: [product],
      onRetry: () => ref.invalidate(productDetailProvider(productId)),
      builder: (_) => _RegistrationForm(
        variantId: variantId,
        registration: product.requireValue.variants
            .where((v) => v.id == variantId)
            .expand((v) => v.sanitaryRegistrations)
            .where((r) => r.id == registrationId)
            .firstOrNull,
      ),
    );
  }
}

class _RegistrationForm extends ConsumerStatefulWidget {
  const _RegistrationForm({required this.variantId, this.registration});

  final int variantId;
  final SanitaryRegistration? registration;

  @override
  ConsumerState<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends ConsumerState<_RegistrationForm> {
  late final _number = TextEditingController(
    text: widget.registration?.registrationNumber,
  );
  late DateTime? _expiry = DateTime.tryParse(
    widget.registration?.expiryDate ?? '',
  );
  late bool _active = widget.registration?.isActive ?? true;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.registration?.id;
    final saved = await ref
        .read(productActionsProvider.notifier)
        .saveRegistration(
          widget.variantId,
          RegistrationDraft(
            number: _number.text.trim(),
            expiryDate: _expiry!,
            isActive: _active,
          ),
          id: id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.registrationSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(productActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.registration == null
          ? l10n.registrationCreate
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _number,
          maxLength: 100,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.registrationNumber,
            errorText: submission.fieldError('registration_number'),
          ),
          validator: requiredText(l10n),
        ),
        DateField(
          label: l10n.registrationExpiry,
          value: _expiry,
          required: true,
          onChanged: (value) => setState(() => _expiry = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.registrationActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
