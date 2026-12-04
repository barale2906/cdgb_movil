import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_centers_providers.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_drafts.dart';
import 'package:sga_bojanini/features/cost_centers/data/medical_service_node.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [priceId]) o editar una tarifa.
class PriceFormPage extends ConsumerWidget {
  const PriceFormPage({required this.procedureId, super.key, this.priceId});

  final int procedureId;
  final int? priceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = priceId;
    final current = id == null
        ? null
        : ref
              .watch(procedurePricesProvider(procedureId))
              .whenData(
                (all) => all.where((price) => price.id == id).firstOrNull,
              );
    return FormPage(
      title: id == null ? l10n.priceNew : l10n.priceEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(procedurePricesProvider(procedureId)),
      builder: (_) =>
          _PriceForm(procedureId: procedureId, price: current?.value),
    );
  }
}

class _PriceForm extends ConsumerStatefulWidget {
  const _PriceForm({required this.procedureId, this.price});

  final int procedureId;
  final ProcedurePrice? price;

  @override
  ConsumerState<_PriceForm> createState() => _PriceFormState();
}

class _PriceFormState extends ConsumerState<_PriceForm> {
  late final _amount = TextEditingController(
    text: AppFormat.plain(widget.price?.unitPrice),
  );
  late final _notes = TextEditingController(text: widget.price?.notes);
  late DateTime? _from = DateTime.tryParse(widget.price?.effectiveFrom ?? '');
  late DateTime? _until = DateTime.tryParse(widget.price?.effectiveTo ?? '');
  late bool _active = widget.price?.isActive ?? true;

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_endsBeforeStart) return;
    final id = widget.price?.id;
    final until = _until;
    final draft = PriceDraft(
      unitPrice: AppFormat.parseDecimal(_amount.text)!,
      effectiveFrom: ColombiaTime.formatDate(_from!),
      effectiveTo: until == null ? null : ColombiaTime.formatDate(until),
      notes: blankToNull(_notes.text),
      isActive: _active,
    );
    final saved = await ref
        .read(costCenterActionsProvider.notifier)
        .write(
          (repository) =>
              repository.savePrice(widget.procedureId, draft, id: id),
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.priceCreated : l10n.priceUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(costCenterActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.price == null ? l10n.priceCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        LabeledTextField(
          label: l10n.priceAmount,
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) =>
              requiredText(l10n)(value) ?? optionalNumber(l10n, min: 0)(value),
        ),
        DateField(
          label: l10n.priceFrom,
          value: _from,
          required: true,
          onChanged: (value) => setState(() => _from = value),
        ),
        DateField(
          label: l10n.priceUntil,
          value: _until,
          firstDate: _from,
          onChanged: (value) => setState(() => _until = value),
        ),
        if (_endsBeforeStart)
          Text(
            l10n.priceRangeError,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        LabeledTextField(
          label: l10n.priceNotes,
          controller: _notes,
          maxLines: 3,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.priceActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }

  bool get _endsBeforeStart =>
      _from != null && _until != null && _until!.isBefore(_from!);
}
