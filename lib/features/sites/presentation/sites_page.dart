import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/sites/site.dart';
import 'package:sga_bojanini/core/sites/site_delete.dart';
import 'package:sga_bojanini/core/sites/site_paths.dart';
import 'package:sga_bojanini/core/sites/site_providers.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/admin_list.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Gestión de sedes: consultar, crear, editar, desactivar y eliminar. Se abre
/// desde los formularios donde se elige una sede.
class SitesPage extends ConsumerWidget {
  const SitesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final idle = !ref.watch(siteActionsProvider).isSubmitting;
    final canEdit = permissions.can(siteEditPermission);
    void edit(Site site) => unawaited(context.push(SitePaths.edit(site.id)));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sitesTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: AdminList<Site>(
                activeProvider: siteSearchProvider,
                allProvider: allSiteSearchProvider,
                searchHint: l10n.sitesSearch,
                emptyMessage: l10n.sitesEmpty,
                canShowInactive: true,
                newLabel: l10n.siteNew,
                onNew: permissions.can(siteCreatePermission)
                    ? () => unawaited(context.push(SitePaths.newSite))
                    : null,
                titleOf: (site) => site.name,
                subtitleOf: (site) => [
                  ?site.address,
                  l10n.siteUsage(site.warehousesCount, site.assetsCount),
                ].join('\n'),
                isActive: (site) => site.isActive,
                onTap: canEdit ? edit : null,
                trailingOf: (site) => ActionMenu(
                  tooltip: l10n.recordOptions(site.name),
                  enabled: idle,
                  actions: [
                    if (canEdit)
                      (label: l10n.recordEdit, run: () => edit(site)),
                    if (permissions.can(siteDeletePermission))
                      (
                        label: l10n.recordDelete,
                        run: () => confirmSiteDelete(context, ref, site),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
