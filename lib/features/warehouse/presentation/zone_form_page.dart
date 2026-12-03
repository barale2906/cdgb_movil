import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/core/warehouse/zone_labels.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/range_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [zoneId]) o editar una zona del almacén [warehouseId].
class ZoneFormPage extends ConsumerWidget {
  const ZoneFormPage({required this.warehouseId, super.key, this.zoneId});

  final int warehouseId;
  final int? zoneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = zoneId;
    final current = id == null ? null : ref.watch(zoneByIdProvider(id));
    return FormPage(
      title: id == null ? l10n.zoneNewTitle : l10n.zoneEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(zoneByIdProvider),
      builder: (_) => _ZoneForm(warehouseId: warehouseId, zone: current?.value),
    );
  }
}

class _ZoneForm extends ConsumerStatefulWidget {
  const _ZoneForm({required this.warehouseId, this.zone});

  final int warehouseId;
  final Zone? zone;

  @override
  ConsumerState<_ZoneForm> createState() => _ZoneFormState();
}

class _ZoneFormState extends ConsumerState<_ZoneForm> {
  static const _maxHumidity = 100.0;

  late final _name = TextEditingController(text: widget.zone?.name);
  late final _code = TextEditingController(text: widget.zone?.code);
  late final _temperature = RangeInput(
    widget.zone?.tempMin,
    widget.zone?.tempMax,
  );
  late final _humidity = RangeInput(
    widget.zone?.humidityMin,
    widget.zone?.humidityMax,
  );
  late final _description = TextEditingController(
    text: widget.zone?.description,
  );
  late String _type = widget.zone?.type ?? 'ambient';

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _temperature.dispose();
    _humidity.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final saved = await ref
        .read(warehouseActionsProvider.notifier)
        .saveZone(
          ZoneDraft(
            warehouseId: widget.warehouseId,
            name: name,
            code: blankToNull(_code.text) ?? codeFromName(name),
            type: _type,
            tempMin: AppFormat.parseDecimal(_temperature.min.text),
            tempMax: AppFormat.parseDecimal(_temperature.max.text),
            humidityMin: AppFormat.parseDecimal(_humidity.min.text),
            humidityMax: AppFormat.parseDecimal(_humidity.max.text),
            description: blankToNull(_description.text),
          ),
          id: widget.zone?.id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.zoneSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(warehouseActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.zone == null ? l10n.zoneCreate : l10n.actionSave,
      timeoutWarning: l10n.warehouseTimeout,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 255,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _code,
          maxLength: 50,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.warehouseCode,
            helperText: l10n.codeFromNameHelp,
            helperMaxLines: 3,
            errorText: submission.fieldError('code'),
          ),
        ),
        OptionDropdown<String>(
          label: l10n.zoneType,
          options: zoneTypeLabels(l10n),
          value: _type,
          onChanged: (type) => setState(() => _type = type ?? _type),
        ),
        RangeFields(
          input: _temperature,
          minLabel: l10n.zoneTempMin,
          maxLabel: l10n.zoneTempMax,
          signed: true,
          minError: submission.fieldError('temp_min'),
          maxError: submission.fieldError('temp_max'),
        ),
        RangeFields(
          input: _humidity,
          minLabel: l10n.zoneHumidityMin,
          maxLabel: l10n.zoneHumidityMax,
          lowest: 0,
          highest: _maxHumidity,
          minError: submission.fieldError('humidity_min'),
          maxError: submission.fieldError('humidity_max'),
        ),
        TextFormField(
          controller: _description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.warehouseDescription),
        ),
      ],
    );
  }
}
