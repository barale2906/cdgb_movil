import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/centers_tab.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/services_tab.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/templates_tab.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Centros de costo y, según permisos, el catálogo de servicios y
/// procedimientos y las plantillas de evolución.
class CostCentersPage extends ConsumerWidget {
  const CostCentersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final tabs = <(String, Widget)>[
      (l10n.costCentersTabCenters, const CentersTab()),
      if (permissions.can(serviceViewPermission))
        (l10n.costCentersTabServices, const ServicesTab()),
      if (permissions.can(templateViewPermission))
        (l10n.costCentersTabTemplates, const TemplatesTab()),
    ];
    if (tabs.length == 1) return tabs.single.$2;
    return DefaultTabController(
      key: ValueKey(tabs.length),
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
