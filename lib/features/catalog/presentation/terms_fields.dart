import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_variant.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Precio, plazo y preferencia: las condiciones que se comparten entre la
/// asignación de una variante y la de una categoría.
class TermsControllers {
  TermsControllers([SupplierTerms? terms])
    : price = TextEditingController(text: AppFormat.plain(terms?.unitPrice)),
      leadTime = TextEditingController(text: terms?.leadTimeDays.toString()),
      sku = TextEditingController(text: terms?.supplierSku),
      preferred = ValueNotifier(terms?.isPreferred ?? false);

  final TextEditingController price;
  final TextEditingController leadTime;
  final TextEditingController sku;
  final ValueNotifier<bool> preferred;

  SupplierTermsDraft draft({int? presentationId}) => SupplierTermsDraft(
    supplierSku: blankToNull(sku.text),
    presentationId: presentationId,
    unitPrice: AppFormat.parseDecimal(price.text) ?? 0,
    leadTimeDays: int.tryParse(leadTime.text.trim()) ?? 0,
    isPreferred: preferred.value,
  );

  void dispose() {
    price.dispose();
    leadTime.dispose();
    sku.dispose();
    preferred.dispose();
  }
}

class TermsFields extends StatelessWidget {
  const TermsFields({required this.controllers, super.key});

  final TermsControllers controllers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: controllers.price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.termsPrice),
          validator: optionalNumber(l10n, min: 0),
        ),
        TextFormField(
          controller: controllers.leadTime,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l10n.termsLeadTime),
          validator: optionalInteger(l10n, min: 0),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: controllers.preferred,
          builder: (_, value, _) => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.termsPreferred),
            value: value,
            onChanged: (next) => controllers.preferred.value = next,
          ),
        ),
      ],
    );
  }
}
