import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/assets/application/asset_catalog_admin.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalogs.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_write.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Una sede con sus sitios y las acciones permitidas sobre cada uno.
class AssetSiteTile extends ConsumerWidget {
  const AssetSiteTile({required this.site, super.key});

  final AssetSite site;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ExpansionTile(
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(site.name),
        subtitle: _Subtitle(
          text: site.address ?? l10n.assetSitePlaces(site.places.length),
          active: site.isActive,
        ),
        trailing: _SiteMenu(site: site),
        shape: const Border(),
        children: [
          if (site.places.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(l10n.assetSiteNoPlaces),
            ),
          for (final place in site.places)
            ListTile(
              minTileHeight: AppSizes.minTouchTarget,
              title: Text(place.name),
              subtitle: _Subtitle(
                text: l10n.assetPlaceAssets(place.assetsCount),
                active: place.isActive,
              ),
              trailing: _PlaceMenu(siteId: site.id, place: place),
            ),
        ],
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.text, required this.active});

  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(text),
        if (!active)
          StatusChip(
            label: AppLocalizations.of(context).statusInactive,
            kind: StatusKind.error,
          ),
      ],
    );
  }
}

class _SiteMenu extends ConsumerWidget {
  const _SiteMenu({required this.site});

  final AssetSite site;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    return ActionMenu(
      tooltip: l10n.recordOptions(site.name),
      enabled: !ref.watch(assetCatalogActionsProvider).isSubmitting,
      actions: [
        if (permissions.can(catalogEditPermission))
          (
            label: l10n.recordEdit,
            run: () => context.push(AssetCatalogPaths.editSite(site.id)),
          ),
        if (permissions.can(catalogCreatePermission))
          (
            label: l10n.assetPlaceAdd,
            run: () => context.push(AssetCatalogPaths.newPlace(site.id)),
          ),
        if (permissions.can(catalogDeletePermission))
          (
            label: l10n.recordDelete,
            run: () => confirmAssetCatalogDelete(
              context,
              ref,
              title: l10n.assetSiteDelete,
              message: l10n.recordDeleteConfirm(site.name),
              done: l10n.assetSiteDeleted,
              delete: (repository) => repository.deleteSite(site.id),
            ),
          ),
      ],
    );
  }
}

class _PlaceMenu extends ConsumerWidget {
  const _PlaceMenu({required this.siteId, required this.place});

  final int siteId;
  final AssetPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    return ActionMenu(
      tooltip: l10n.recordOptions(place.name),
      enabled: !ref.watch(assetCatalogActionsProvider).isSubmitting,
      actions: [
        if (permissions.can(catalogEditPermission))
          (
            label: l10n.recordEdit,
            run: () => context.push(
              AssetCatalogPaths.editPlace(siteId, place.id),
            ),
          ),
        if (permissions.can(catalogDeletePermission))
          (
            label: l10n.recordDelete,
            run: () => confirmAssetCatalogDelete(
              context,
              ref,
              title: l10n.assetPlaceDelete,
              message: l10n.recordDeleteConfirm(place.name),
              done: l10n.assetPlaceDeleted,
              delete: (repository) => repository.deletePlace(place.id),
            ),
          ),
      ],
    );
  }
}
