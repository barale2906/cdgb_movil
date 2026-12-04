import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_tabs.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Listas de referencia: categorías, unidades, clasificaciones y
/// presentaciones.
class CatalogSettingsPage extends StatelessWidget {
  const CatalogSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.catalogSettingsTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.catalogTabCategories),
              Tab(text: l10n.catalogTabUnits),
              Tab(text: l10n.catalogTabClassifications),
              Tab(text: l10n.catalogTabPresentations),
            ],
          ),
        ),
        body: const SafeArea(
          child: Column(
            children: [
              OfflineBanner(),
              Expanded(
                child: TabBarView(
                  children: [
                    CategoriesTab(),
                    UnitsTab(),
                    ClassificationsTab(),
                    PresentationsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
