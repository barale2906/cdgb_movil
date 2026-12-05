import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_providers.dart';
import 'package:sga_bojanini/features/warehouse/presentation/zone_fields.dart';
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
  late final _input = ZoneInput(
    name: widget.zone?.name,
    code: widget.zone?.code,
    type: widget.zone?.type,
    tempMin: widget.zone?.tempMin,
    tempMax: widget.zone?.tempMax,
    humidityMin: widget.zone?.humidityMin,
    humidityMax: widget.zone?.humidityMax,
    description: widget.zone?.description,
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
        .saveZone(
          widget.warehouseId,
          _input.toDraft(warehouseId: widget.warehouseId),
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
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [ZoneFields(input: _input, fieldError: submission.fieldError)],
    );
  }
}
