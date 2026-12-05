import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/assets/application/assets_providers.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_form.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Registrar (sin [assetId]) o editar un activo. Al editar solo cambian los
/// datos generales: la ubicación y el estado tienen sus propios flujos.
class AssetFormPage extends ConsumerWidget {
  const AssetFormPage({super.key, this.assetId});

  final int? assetId;

  static const newPath = '/assets/new';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = assetId;
    final filters = ref.watch(assetFiltersProvider);
    final asset = id == null ? null : ref.watch(assetDetailProvider(id));
    // FormPage conserva el formulario (y lo escrito) mientras se recargan los
    // catálogos, p. ej. tras gestionar sedes.
    return FormPage(
      title: id == null ? l10n.assetNewTitle : l10n.assetEditTitle,
      sources: [filters, ?asset],
      onRetry: () {
        ref.invalidate(assetFiltersProvider);
        if (id != null) ref.invalidate(assetDetailProvider(id));
      },
      builder: (_) =>
          AssetForm(filters: filters.requireValue, asset: asset?.value),
    );
  }
}
