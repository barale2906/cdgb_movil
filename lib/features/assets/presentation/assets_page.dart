import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_categories_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_sites_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/assets_list_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/transfers_tab.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Activos: la lista del parque, los traslados y los catálogos de categorías y
/// ubicaciones.
class AssetsPage extends StatelessWidget {
  const AssetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = <(String, Widget)>[
      (l10n.assetsTabAssets, const AssetsListTab()),
      (l10n.assetsTabTransfers, const TransfersTab()),
      (l10n.assetsTabCategories, const AssetCategoriesTab()),
      (l10n.assetsTabSites, const AssetSitesTab()),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          Material(
            color: AppColors.surface,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              tabs: [for (final tab in tabs) Tab(text: tab.$1)],
            ),
          ),
          Expanded(
            child: TabBarView(children: [for (final tab in tabs) tab.$2]),
          ),
        ],
      ),
    );
  }
}
