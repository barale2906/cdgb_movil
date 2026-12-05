import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/sites/site_paths.dart';
import 'package:sga_bojanini/core/sites/site_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_site_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Sedes con sus sitios. Quien edita puede ver también los inactivos.
class AssetSitesTab extends ConsumerStatefulWidget {
  const AssetSitesTab({super.key});

  @override
  ConsumerState<AssetSitesTab> createState() => _AssetSitesTabState();
}

class _AssetSitesTabState extends ConsumerState<AssetSitesTab> {
  bool _showInactive = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final provider = _showInactive ? allSiteListProvider : siteListProvider;
    final sites = ref.watch(provider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: permissions.can(siteCreatePermission)
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => unawaited(context.push(SitePaths.newSite)),
              icon: const Icon(Icons.add),
              label: Text(l10n.siteNew),
            )
          : null,
      body: Column(
        children: [
          if (permissions.canAny([siteEditPermission, catalogEditPermission]))
            SwitchListTile(
              title: Text(l10n.catalogShowInactive),
              value: _showInactive,
              onChanged: (value) => setState(() => _showInactive = value),
            ),
          Expanded(
            child: sites.when(
              skipLoadingOnReload: true,
              loading: () => const SkeletonList(),
              error: (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (items) => items.isEmpty
                  ? EmptyState(
                      icon: Icons.location_city_outlined,
                      message: l10n.sitesEmpty,
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(provider.future),
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.fabClearance,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (_, index) =>
                            AssetSiteTile(site: items[index]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
