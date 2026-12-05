import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/location_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Una ubicación de una zona que se está creando.
class LocationDraftPage extends StatefulWidget {
  const LocationDraftPage({required this.takenCodes, super.key, this.location});

  /// La ubicación que se corrige; sin ella se agrega una.
  final LocationDraft? location;

  /// Códigos de las demás ubicaciones de la zona.
  final List<String> takenCodes;

  @override
  State<LocationDraftPage> createState() => _LocationDraftPageState();
}

class _LocationDraftPageState extends State<LocationDraftPage> {
  late final _input = LocationInput(
    name: widget.location?.name,
    code: typedCode(widget.location?.name, widget.location?.code),
    volumeCm3: widget.location?.volumeCm3,
    maxWeightKg: widget.location?.maxWeightKg,
    description: widget.location?.description,
  );

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isNew = widget.location == null;
    return DraftPage<LocationDraft>(
      title: isNew ? l10n.locationNewTitle : l10n.locationEditTitle,
      submitLabel: isNew ? l10n.locationAdd : l10n.draftAccept,
      result: _input.toDraft,
      children: [
        LocationFields(input: _input, takenCodes: widget.takenCodes),
      ],
    );
  }
}
