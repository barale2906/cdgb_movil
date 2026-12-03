import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/core/warehouse/zone_labels.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_actions.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/features/monitoring/data/sensor_requests.dart';
import 'package:sga_bojanini/features/monitoring/presentation/calibration_fields.dart';
import 'package:sga_bojanini/features/monitoring/presentation/monitoring_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Datos del equipo: almacén y zona, nombre, variable y unidad. Al crear se
/// puede adjuntar el certificado de calibración; al editar, activarlo.
class SensorForm extends ConsumerStatefulWidget {
  const SensorForm({
    required this.zones,
    required this.warehouses,
    super.key,
    this.sensor,
  });

  final List<Zone> zones;
  final List<WarehouseSummary> warehouses;
  final Sensor? sensor;

  @override
  ConsumerState<SensorForm> createState() => _SensorFormState();
}

class _SensorFormState extends ConsumerState<SensorForm> {
  final _certificate = CalibrationInput();
  late final _name = TextEditingController(text: widget.sensor?.name);
  late SensorType _type = switch (widget.sensor?.type) {
    SensorType.humidity => SensorType.humidity,
    _ => SensorType.temperature,
  };
  late final _unit = TextEditingController(
    text: widget.sensor?.unit ?? defaultSensorUnit(_type),
  );
  late int? _zoneId = widget.sensor?.zoneId ?? widget.sensor?.zone?.id;
  late int? _warehouseId = _initialWarehouse();
  late bool _active = widget.sensor?.isActive ?? true;
  bool _attach = false;

  bool get _isEdit => widget.sensor != null;

  /// Zonas elegibles: las activas y la que ya tiene el equipo.
  List<Zone> get _selectableZones => [
    for (final zone in widget.zones)
      if (zone.isActive || zone.id == widget.sensor?.zoneId) zone,
  ];

  List<WarehouseSummary> get _warehousesWithZones {
    final ids = {for (final zone in _selectableZones) zone.warehouseId};
    return [
      for (final warehouse in widget.warehouses)
        if (ids.contains(warehouse.id)) warehouse,
    ];
  }

  int? _initialWarehouse() {
    for (final zone in widget.zones) {
      if (zone.id == _zoneId) return zone.warehouseId;
    }
    final options = _warehousesWithZones;
    return options.length == 1 ? options.single.id : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _certificate.dispose();
    super.dispose();
  }

  void _selectType(SensorType type) {
    // La unidad sugerida sigue al tipo solo si no se escribió otra.
    final suggested = SensorType.values.map(defaultSensorUnit);
    if (_unit.text.isEmpty || suggested.contains(_unit.text)) {
      _unit.text = defaultSensorUnit(type);
    }
    setState(() => _type = type);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(sensorActionsProvider.notifier)
        .save(
          SensorDraft(
            zoneId: _zoneId!,
            name: _name.text,
            type: _type,
            unit: _unit.text,
            code: widget.sensor?.code,
            isActive: _isEdit ? _active : null,
          ),
          sensorId: widget.sensor?.id,
          certificate: !_isEdit && _attach ? _certificate.draft : null,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      _isEdit ? l10n.sensorUpdated : l10n.sensorCreated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(sensorActionsProvider);
    final error = submission.error;
    final warehouses = _warehousesWithZones;
    final zones = [
      for (final zone in _selectableZones)
        if (zone.warehouseId == _warehouseId) zone,
    ];
    final zone = zones.where((z) => z.id == _zoneId).firstOrNull;
    final required = requiredText(l10n);
    String? chosen(int? value) =>
        value == null ? l10n.validationRequired : null;

    return WriteForm(
      submission: submission,
      submitLabel: _isEdit ? l10n.sensorSave : l10n.sensorCreate,
      timeoutWarning: l10n.sensorTimeout,
      onSubmit: _save,
      children: [
        if (warehouses.isEmpty)
          AlertBanner(message: l10n.sensorNoZones, kind: StatusKind.info),
        OptionDropdown<int>(
          label: l10n.sensorWarehouse,
          options: {for (final w in warehouses) w.id: w.name},
          value: _warehouseId,
          validator: chosen,
          onChanged: (id) => setState(() {
            if (id != _warehouseId) _zoneId = null;
            _warehouseId = id;
          }),
        ),
        OptionDropdown<int>(
          label: l10n.sensorZoneField,
          options: {for (final z in zones) z.id: z.name},
          value: _zoneId,
          validator: chosen,
          onChanged: (id) => setState(() => _zoneId = id),
        ),
        if (submission.fieldError('zone_id') case final message?)
          Text(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (zone != null)
          Text(
            zoneConditions(l10n, zone),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        TextFormField(
          controller: _name,
          maxLength: 255,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.sensorName,
            errorText: submission.fieldError('name'),
          ),
          validator: required,
        ),
        OptionDropdown<SensorType>(
          label: l10n.sensorTypeField,
          options: {
            for (final type in selectableSensorTypes)
              type: sensorTypeLabel(l10n, type),
          },
          value: _type,
          onChanged: (type) {
            if (type != null) _selectType(type);
          },
        ),
        TextFormField(
          controller: _unit,
          maxLength: 10,
          decoration: InputDecoration(
            labelText: l10n.sensorUnit,
            errorText: submission.fieldError('unit'),
          ),
          validator: required,
        ),
        if (_isEdit)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.sensorActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          )
        else
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.sensorAttachCertificate),
            subtitle: Text(l10n.sensorAttachCertificateHelp),
            value: _attach,
            onChanged: (value) => setState(() => _attach = value),
          ),
        if (!_isEdit && _attach)
          CalibrationFields(
            input: _certificate,
            errors: error is ValidationException ? error : null,
            errorPrefix: CalibrationDraft.sensorPrefix,
          ),
      ],
    );
  }
}
