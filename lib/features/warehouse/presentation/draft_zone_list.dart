import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/warehouse/zone_labels.dart';
import 'package:sga_bojanini/core/widgets/confirm_dialog.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_list.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/zone_draft_page.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Zonas de un almacén que se está creando.
class DraftZoneList extends StatelessWidget {
  const DraftZoneList({
    required this.zones,
    required this.onChanged,
    required this.errorOf,
    super.key,
  });

  final List<ZoneDraft> zones;
  final ValueChanged<List<ZoneDraft>> onChanged;

  /// Mensaje del servidor sobre la zona en esa posición, si lo hay.
  final String? Function(int index) errorOf;

  Future<void> _open(BuildContext context, [int? index]) async {
    final zone = await DraftPage.open<ZoneDraft>(
      context,
      ZoneDraftPage(
        zone: index == null ? null : zones[index],
        takenCodes: [
          for (final (i, other) in zones.indexed)
            if (i != index) other.code,
        ],
      ),
    );
    if (zone == null) return;
    onChanged(
      index == null ? [...zones, zone] : ([...zones]..[index] = zone),
    );
  }

  Future<void> _remove(BuildContext context, int index) async {
    final l10n = AppLocalizations.of(context);
    final zone = zones[index];
    // Una zona sin ubicaciones se rehace en un momento: no se pregunta.
    final confirmed =
        zone.locations.isEmpty ||
        await ConfirmDialog.show(
          context,
          title: l10n.zoneDelete,
          message: l10n.zoneDeleteConfirm(zone.name),
          confirmLabel: l10n.zoneDelete,
          destructive: true,
        );
    if (confirmed) onChanged([...zones]..removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DraftList(
      title: l10n.capacityZones,
      emptyMessage: l10n.draftZonesEmpty,
      addLabel: l10n.zoneAdd,
      items: [
        for (final (index, zone) in zones.indexed)
          DraftItem(
            title: zone.name,
            subtitle: [
              ?zoneTypeLabels(l10n)[zone.type],
              l10n.capacityLocationCount(zone.locations.length),
            ].join(' · '),
            error: errorOf(index),
          ),
      ],
      onAdd: () => unawaited(_open(context)),
      onEdit: (index) => unawaited(_open(context, index)),
      onRemove: (index) => unawaited(_remove(context, index)),
    );
  }
}
