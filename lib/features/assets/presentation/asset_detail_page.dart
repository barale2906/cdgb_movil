import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/assets/application/assets_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_comments_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_data_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_documents_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_history_tab.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_maintenance_tab.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Ficha del activo: datos, mantenimiento, historial, comentarios y
/// documentos.
class AssetDetailPage extends ConsumerWidget {
  const AssetDetailPage({required this.assetId, super.key});

  final int assetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final asset = ref.watch(assetDetailProvider(assetId));
    return Scaffold(
      appBar: AppBar(title: Text(asset.value?.code ?? l10n.assetDetailTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: asset.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(assetDetailProvider(assetId)),
                ),
                data: (data) => _Tabs(asset: data),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends ConsumerWidget {
  const _Tabs({required this.asset});

  final Asset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final showMaintenance =
        asset.requiresMaintenance &&
        ref.watch(permissionServiceProvider).can('activos_mantenimientos.ver');
    final tabs = <(String, Widget)>[
      (l10n.assetTabData, AssetDataTab(asset: asset)),
      if (showMaintenance)
        (l10n.assetTabMaintenance, AssetMaintenanceTab(asset: asset)),
      (l10n.assetTabHistory, AssetHistoryTab(assetId: asset.id)),
      (l10n.assetTabComments, AssetCommentsTab(assetId: asset.id)),
      (l10n.assetTabDocuments, AssetDocumentsTab(assetId: asset.id)),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          Material(
            color: AppColors.surface,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [for (final (label, _) in tabs) Tab(text: label)],
            ),
          ),
          Expanded(
            child: TabBarView(children: [for (final (_, view) in tabs) view]),
          ),
        ],
      ),
    );
  }
}
