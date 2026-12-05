import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_list.dart';
import 'package:sga_bojanini/features/warehouse/presentation/draft_page.dart';
import 'package:sga_bojanini/features/warehouse/presentation/location_draft_page.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Ubicaciones de una zona que se está creando.
class DraftLocationList extends StatelessWidget {
  const DraftLocationList({
    required this.locations,
    required this.onChanged,
    super.key,
  });

  final List<LocationDraft> locations;
  final ValueChanged<List<LocationDraft>> onChanged;

  Future<void> _open(BuildContext context, [int? index]) async {
    final location = await DraftPage.open<LocationDraft>(
      context,
      LocationDraftPage(
        location: index == null ? null : locations[index],
        takenCodes: [
          for (final (i, other) in locations.indexed)
            if (i != index) other.code,
        ],
      ),
    );
    if (location == null) return;
    onChanged(
      index == null
          ? [...locations, location]
          : ([...locations]..[index] = location),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DraftList(
      title: l10n.draftLocationsTitle,
      emptyMessage: l10n.draftLocationsEmpty,
      addLabel: l10n.locationAdd,
      items: [
        for (final location in locations)
          DraftItem(title: location.name, subtitle: location.code),
      ],
      onAdd: () => unawaited(_open(context)),
      onEdit: (index) => unawaited(_open(context, index)),
      onRemove: (index) => onChanged([...locations]..removeAt(index)),
    );
  }
}
