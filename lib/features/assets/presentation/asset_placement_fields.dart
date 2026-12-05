import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/models/named_ref.dart';
import 'package:sga_bojanini/core/sites/site.dart';
import 'package:sga_bojanini/core/sites/with_manage_sites.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalogs.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Ubicación, responsable y estado iniciales de un activo nuevo. El estado
/// vive en el formulario que lo contiene.
class AssetPlacementFields extends StatelessWidget {
  const AssetPlacementFields({
    required this.filters,
    required this.siteId,
    required this.placeId,
    required this.responsible,
    required this.status,
    required this.comment,
    required this.required,
    required this.onSite,
    required this.onPlace,
    required this.onSitesManaged,
    required this.onResponsible,
    required this.onStatus,
    super.key,
  });

  final AssetFilters filters;
  final int? siteId;
  final int? placeId;
  final NamedRef? responsible;
  final AssetStatus? status;
  final TextEditingController comment;
  final String? Function(Object?) required;
  final ValueChanged<int?> onSite;
  final ValueChanged<int?> onPlace;

  /// Al volver de gestionar sedes, con el id de la creada allí.
  final ValueChanged<int?> onSitesManaged;
  final ValueChanged<NamedRef?> onResponsible;
  final ValueChanged<AssetStatus?> onStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AppSpacing.md);
    final site = filters.sites.where((s) => s.id == siteId).firstOrNull;
    return Column(
      children: [
        WithManageSites(
          onManaged: onSitesManaged,
          child: OptionDropdown<int>(
            label: l10n.siteField,
            options: {for (final s in filters.sites) s.id: s.name},
            value: siteId,
            validator: required,
            onChanged: onSite,
          ),
        ),
        gap,
        OptionDropdown<int>(
          label: l10n.assetFormPlace,
          options: {
            for (final p in site?.places ?? const <SitePlace>[]) p.id: p.name,
          },
          value: placeId,
          validator: required,
          onChanged: onPlace,
        ),
        if (site != null) _AddPlaceButton(siteId: site.id),
        gap,
        OptionDropdown<NamedRef>(
          label: l10n.assetResponsible,
          nullLabel: l10n.assetFormKeepResponsible,
          options: {for (final u in filters.users) u: u.name},
          value: responsible,
          onChanged: onResponsible,
        ),
        gap,
        OptionDropdown<AssetStatus>(
          label: l10n.assetFormInitialStatus,
          nullLabel: l10n.assetFormInitialStatusDefault,
          options: {
            for (final option in filters.settableStatuses)
              if (AssetStatus.parse(option.value) != AssetStatus.unknown)
                AssetStatus.parse(option.value): assetStatusLabel(
                  l10n,
                  AssetStatus.parse(option.value),
                ),
          },
          value: status,
          onChanged: onStatus,
        ),
        gap,
        LabeledTextField(
          label: l10n.assetFormInitialComment,
          controller: comment,
          maxLines: 2,
        ),
      ],
    );
  }
}

/// Una sede recién creada no tiene sitios: se agregan sin salir del alta.
class _AddPlaceButton extends ConsumerWidget {
  const _AddPlaceButton({required this.siteId});

  final int siteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canCreate = ref.watch(
      permissionServiceProvider.select((p) => p.can(catalogCreatePermission)),
    );
    if (!canCreate) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: () =>
            unawaited(context.push(AssetCatalogPaths.newPlace(siteId))),
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context).assetPlaceAdd),
      ),
    );
  }
}
