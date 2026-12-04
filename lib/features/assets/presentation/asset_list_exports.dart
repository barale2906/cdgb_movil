import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/share_download_button.dart';
import 'package:sga_bojanini/features/assets/data/asset_export_repository.dart';
import 'package:sga_bojanini/features/assets/data/assets_repository.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Etiquetas y exportación de los activos que muestra la lista.
class AssetListExports extends ConsumerWidget {
  const AssetListExports({required this.query, super.key});

  final AssetQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canExport = ref
        .watch(permissionServiceProvider)
        .can(assetExportPermission);
    return ShareDownloadButton(
      fetch: () => ref.read(assetExportRepositoryProvider).inventory(query),
      fileName: 'inventario-activos.xlsx',
      builder: (onShare) => ActionMenu(
        tooltip: l10n.assetPrintExport,
        enabled: onShare != null,
        actions: [
          (
            label: l10n.assetListLabels,
            run: () => context.push(AssetCatalogPaths.labels, extra: query),
          ),
          if (canExport)
            (
              label: l10n.assetExportInventory,
              run: () {
                onShare?.call();
                return null;
              },
            ),
        ],
      ),
    );
  }
}
