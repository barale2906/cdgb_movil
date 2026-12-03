import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/features/warehouse/data/location.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/volume_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear una ubicación en la zona [zoneId] o editar la [locationId].
class LocationFormPage extends ConsumerWidget {
  const LocationFormPage({
    required this.warehouseId,
    super.key,
    this.zoneId,
    this.locationId,
  }) : assert(zoneId != null || locationId != null, 'Falta zona o ubicación');

  final int warehouseId;
  final int? zoneId;
  final int? locationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = locationId;
    final current = id == null ? null : ref.watch(locationByIdProvider(id));
    return FormPage(
      title: id == null ? l10n.locationNewTitle : l10n.locationEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(locationByIdProvider),
      builder: (_) => _LocationForm(
        warehouseId: warehouseId,
        zoneId: current?.value?.zoneId ?? zoneId!,
        location: current?.value,
      ),
    );
  }
}

class _LocationForm extends ConsumerStatefulWidget {
  const _LocationForm({
    required this.warehouseId,
    required this.zoneId,
    this.location,
  });

  final int warehouseId;
  final int zoneId;
  final Location? location;

  @override
  ConsumerState<_LocationForm> createState() => _LocationFormState();
}

class _LocationFormState extends ConsumerState<_LocationForm> {
  late final _name = TextEditingController(text: widget.location?.name);
  late final _code = TextEditingController(text: widget.location?.code);
  late final _volume = VolumeInput(widget.location?.volumeCm3);
  late final _weight = TextEditingController(
    text: AppFormat.plain(widget.location?.maxWeightKg),
  );
  late final _description = TextEditingController(
    text: widget.location?.description,
  );

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _volume.dispose();
    _weight.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final saved = await ref
        .read(warehouseActionsProvider.notifier)
        .saveLocation(
          widget.warehouseId,
          LocationDraft(
            zoneId: widget.zoneId,
            name: name,
            code: blankToNull(_code.text) ?? codeFromName(name),
            volumeCm3: AppFormat.parseDecimal(_volume.total.text),
            maxWeightKg: AppFormat.parseDecimal(_weight.text),
            description: blankToNull(_description.text),
          ),
          id: widget.location?.id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.locationSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(warehouseActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.location == null
          ? l10n.locationCreate
          : l10n.actionSave,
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
        VolumeFields(
          input: _volume,
          errorText: submission.fieldError('volume_cm3'),
        ),
        TextFormField(
          controller: _weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.locationMaxWeight,
            errorText: submission.fieldError('max_weight_kg'),
          ),
          validator: optionalNumber(l10n, min: 0),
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
