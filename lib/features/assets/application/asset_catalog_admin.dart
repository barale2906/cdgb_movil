import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/assets/application/assets_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_repository.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalogs.dart';
import 'package:sga_bojanini/features/assets/data/asset_export_repository.dart';
import 'package:sga_bojanini/features/assets/data/assets_repository.dart';

/// Categorías activas.
final FutureProviderFamily<List<AssetCategory>, String> categoryListProvider =
    FutureProvider.autoDispose.family<List<AssetCategory>, String>(
      (ref, search) =>
          ref.watch(assetCatalogRepositoryProvider).categories(search: search),
    );

/// Todas las categorías, incluidas las inactivas.
final FutureProviderFamily<List<AssetCategory>, String>
allCategoryListProvider = FutureProvider.autoDispose
    .family<List<AssetCategory>, String>(
      (ref, search) => ref
          .watch(assetCatalogRepositoryProvider)
          .categories(search: search, activeOnly: false),
    );

final FutureProvider<List<AssetSite>> siteListProvider =
    FutureProvider.autoDispose<List<AssetSite>>(
      (ref) => ref.watch(assetCatalogRepositoryProvider).sites(),
    );

/// Todas las sedes y sitios, incluidos los inactivos.
final FutureProvider<List<AssetSite>> allSiteListProvider =
    FutureProvider.autoDispose<List<AssetSite>>(
      (ref) =>
          ref.watch(assetCatalogRepositoryProvider).sites(activeOnly: false),
    );

final FutureProviderFamily<Uint8List, int> assetLabelProvider = FutureProvider
    .autoDispose
    .family<Uint8List, int>(
      (ref, id) => ref.watch(assetExportRepositoryProvider).label(id),
    );

final FutureProviderFamily<Uint8List, AssetQuery> assetLabelsProvider =
    FutureProvider.autoDispose.family<Uint8List, AssetQuery>(
      (ref, query) => ref.watch(assetExportRepositoryProvider).labels(query),
    );

/// Escrituras de los catálogos. Las listas se recargan también tras un error,
/// para ver qué quedó antes de repetir.
class AssetCatalogActions extends SubmissionNotifier {
  Future<bool> write(
    Future<void> Function(AssetCatalogRepository repository) action,
  ) async {
    if (state.isSubmitting) return false;
    final done = await run(
      () => action(ref.read(assetCatalogRepositoryProvider)),
    );
    if (ref.mounted) {
      ref
        ..invalidate(categoryListProvider)
        ..invalidate(allCategoryListProvider)
        ..invalidate(siteListProvider)
        ..invalidate(allSiteListProvider)
        ..invalidate(assetFiltersProvider);
    }
    return done;
  }
}

final NotifierProvider<AssetCatalogActions, SubmissionState>
assetCatalogActionsProvider =
    NotifierProvider.autoDispose<AssetCatalogActions, SubmissionState>(
      AssetCatalogActions.new,
    );
