import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/features/warehouse/data/location.dart';
import 'package:sga_bojanini/features/warehouse/presentation/location_fields.dart';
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
  late final _input = LocationInput(
    name: widget.location?.name,
    code: widget.location?.code,
    volumeCm3: widget.location?.volumeCm3,
    maxWeightKg: widget.location?.maxWeightKg,
    description: widget.location?.description,
  );

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(warehouseActionsProvider.notifier)
        .saveLocation(
          widget.warehouseId,
          _input.toDraft(zoneId: widget.zoneId),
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
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        LocationFields(input: _input, fieldError: submission.fieldError),
      ],
    );
  }
}
