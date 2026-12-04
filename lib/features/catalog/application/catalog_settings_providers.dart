import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings_repository.dart';

final FutureProviderFamily<List<ProductCategory>, String>
categorySearchProvider = FutureProvider.autoDispose
    .family<List<ProductCategory>, String>(
      (ref, search) => ref
          .watch(catalogSettingsRepositoryProvider)
          .categories(search: search),
    );

final FutureProviderFamily<List<UnitOfMeasure>, String> unitSearchProvider =
    FutureProvider.autoDispose.family<List<UnitOfMeasure>, String>(
      (ref, search) =>
          ref.watch(catalogSettingsRepositoryProvider).units(search: search),
    );

final FutureProviderFamily<List<ProductClassification>, String>
classificationSearchProvider = FutureProvider.autoDispose
    .family<List<ProductClassification>, String>(
      (ref, search) => ref
          .watch(catalogSettingsRepositoryProvider)
          .classifications(search: search),
    );

final FutureProviderFamily<ProductCategory, int> categoryByIdProvider =
    FutureProvider.autoDispose.family<ProductCategory, int>(
      (ref, id) => ref.watch(catalogSettingsRepositoryProvider).category(id),
    );

final FutureProviderFamily<UnitOfMeasure, int> unitByIdProvider = FutureProvider
    .autoDispose
    .family<UnitOfMeasure, int>(
      (ref, id) => ref.watch(catalogSettingsRepositoryProvider).unit(id),
    );

final FutureProviderFamily<ProductClassification, int>
classificationByIdProvider = FutureProvider.autoDispose
    .family<ProductClassification, int>(
      (ref, id) =>
          ref.watch(catalogSettingsRepositoryProvider).classification(id),
    );

/// Todas las presentaciones; no hay consulta por id.
final FutureProvider<List<ProductPresentation>> allPresentationsProvider =
    FutureProvider.autoDispose<List<ProductPresentation>>(
      (ref) => ref.watch(catalogSettingsRepositoryProvider).presentations(),
    );

/// Presentaciones filtradas aquí por nombre o código.
final FutureProviderFamily<List<ProductPresentation>, String>
presentationSearchProvider = FutureProvider.autoDispose
    .family<List<ProductPresentation>, String>((ref, search) async {
      final all = await ref.watch(allPresentationsProvider.future);
      final query = search.trim().toLowerCase();
      return [
        for (final item in all)
          if (query.isEmpty ||
              item.name.toLowerCase().contains(query) ||
              (item.code?.toLowerCase().contains(query) ?? false))
            item,
      ];
    });
