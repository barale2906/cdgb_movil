import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_location_list.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/zone_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Una zona, con sus ubicaciones, de un almacén que se está creando.
class ZoneDraftPage extends ConsumerStatefulWidget {
  const ZoneDraftPage({required this.takenCodes, super.key, this.zone});

  /// La zona que se corrige; sin ella se agrega una.
  final ZoneDraft? zone;

  /// Códigos de las demás zonas.
  final List<String> takenCodes;

  @override
  ConsumerState<ZoneDraftPage> createState() => _ZoneDraftPageState();
}

class _ZoneDraftPageState extends ConsumerState<ZoneDraftPage> {
  late final _input = ZoneInput(
    name: widget.zone?.name,
    code: typedCode(widget.zone?.name, widget.zone?.code),
    type: widget.zone?.type,
    tempMin: widget.zone?.tempMin,
    tempMax: widget.zone?.tempMax,
    humidityMin: widget.zone?.humidityMin,
    humidityMax: widget.zone?.humidityMax,
    description: widget.zone?.description,
  );
  late List<LocationDraft> _locations = widget.zone?.locations ?? const [];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canAddLocations = ref
        .watch(permissionServiceProvider)
        .can('ubicaciones.crear');
    return DraftPage<ZoneDraft>(
      title: widget.zone == null ? l10n.zoneNewTitle : l10n.zoneEditTitle,
      submitLabel: widget.zone == null ? l10n.zoneAdd : l10n.draftAccept,
      result: () => _input.toDraft(locations: _locations),
      children: [
        ZoneFields(input: _input, takenCodes: widget.takenCodes),
        if (canAddLocations)
          DraftLocationList(
            locations: _locations,
            onChanged: (locations) => setState(() => _locations = locations),
          ),
      ],
    );
  }
}
