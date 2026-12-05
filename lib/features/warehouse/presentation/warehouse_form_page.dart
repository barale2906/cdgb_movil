import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/sites/site.dart';
import 'package:sga_bojanini/core/sites/site_providers.dart';
import 'package:sga_bojanini/core/sites/with_manage_sites.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_zone_list.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [warehouseId]) o editar un almacén.
class WarehouseFormPage extends ConsumerWidget {
  const WarehouseFormPage({super.key, this.warehouseId});

  final int? warehouseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = warehouseId;
    final current = id == null ? null : ref.watch(warehouseByIdProvider(id));
    return FormPage(
      title: id == null ? l10n.warehouseNewTitle : l10n.warehouseEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(warehouseByIdProvider),
      builder: (_) => _WarehouseForm(warehouse: current?.value),
    );
  }
}

class _WarehouseForm extends ConsumerStatefulWidget {
  const _WarehouseForm({this.warehouse});

  final WarehouseSummary? warehouse;

  @override
  ConsumerState<_WarehouseForm> createState() => _WarehouseFormState();
}

class _WarehouseFormState extends ConsumerState<_WarehouseForm> {
  late final _name = TextEditingController(text: widget.warehouse?.name);
  late final _code = TextEditingController(text: widget.warehouse?.code);
  late final _address = TextEditingController(text: widget.warehouse?.address);
  late final _description = TextEditingController(
    text: widget.warehouse?.description,
  );
  late bool _active = widget.warehouse?.isActive ?? true;
  late int? _siteId = widget.warehouse?.siteId;

  /// Zonas que se crearán con el almacén nuevo.
  List<ZoneDraft> _zones = const [];

  /// Sedes elegibles: las activas y la que el almacén ya tiene.
  List<Site> _selectable(List<Site> all) => [
    for (final site in all)
      if (site.isActive || site.id == widget.warehouse?.siteId) site,
  ];

  /// La sede elegida, si aún se puede elegir. Un almacén nuevo con una sola
  /// sede posible no obliga a elegirla.
  int? _selectedSite(List<Site>? all) {
    final ids = [for (final site in _selectable(all ?? const [])) site.id];
    if (ids.contains(_siteId)) return _siteId;
    return widget.warehouse == null && ids.length == 1 ? ids.single : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _address.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(warehouseActionsProvider.notifier);
    final draft = WarehouseDraft(
      name: _name.text.trim(),
      siteId: _selectedSite(ref.read(allSiteListProvider).value),
      code: blankToNull(_code.text),
      address: blankToNull(_address.text),
      description: blankToNull(_description.text),
      isActive: widget.warehouse == null ? null : _active,
      zones: _zones,
    );
    final id = widget.warehouse?.id;
    final String message;
    if (id == null) {
      final created = await actions.createWarehouse(draft);
      if (created == null || !mounted) return;
      message = await _isAssigned(created.id)
          ? l10n.warehouseCreated
          : l10n.warehouseCreatedUnassigned;
    } else {
      if (!await actions.updateWarehouse(id, draft)) return;
      message = l10n.warehouseUpdated;
    }
    if (!mounted) return;
    AppSnackbar.show(context, message);
    context.pop();
  }

  /// Un servidor anterior solo asigna el almacén nuevo a los
  /// superadministradores: quien lo crea puede no verlo. Si no se puede saber,
  /// no se avisa.
  Future<bool> _isAssigned(int id) async {
    try {
      final mine = await ref.read(warehousesProvider.future);
      return mine.any((warehouse) => warehouse.id == id);
    } on ApiException {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(warehouseActionsProvider);
    final sites = ref.watch(allSiteListProvider);
    final canAddZones =
        widget.warehouse == null &&
        ref.watch(permissionServiceProvider).can('zonas.crear');
    final names = {
      for (final site in sites.value ?? <Site>[]) site.id: site.name,
    };
    return WriteForm(
      submission: submission,
      submitLabel: widget.warehouse == null
          ? l10n.warehouseCreate
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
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
            labelText: l10n.fieldCode,
            helperText: l10n.codeFromNameHelp,
            helperMaxLines: 3,
            errorText: submission.fieldError('code'),
          ),
        ),
        WithManageSites(
          onManaged: (created) => setState(() => _siteId = created ?? _siteId),
          child: AsyncOptionDropdown<int>(
            label: l10n.siteField,
            options: sites.whenData(
              (all) => [for (final site in _selectable(all)) site.id],
            ),
            labelOf: (id) => names[id] ?? '',
            value: _selectedSite(sites.value),
            onChanged: (value) => setState(() => _siteId = value),
            onRetry: () => ref.invalidate(allSiteListProvider),
            validator: (value) =>
                value == null ? l10n.validationRequired : null,
            emptyMessage: l10n.sitesNoneActive,
          ),
        ),
        TextFormField(
          controller: _address,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.warehouseAddress),
        ),
        TextFormField(
          controller: _description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.fieldDescription),
        ),
        if (widget.warehouse != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.warehouseActive),
            subtitle: Text(l10n.warehouseActiveHelp),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
        if (canAddZones)
          DraftZoneList(
            zones: _zones,
            onChanged: (zones) => setState(() => _zones = zones),
            errorOf: (index) => submission.firstErrorUnder('zones.$index.'),
          ),
      ],
    );
  }
}
