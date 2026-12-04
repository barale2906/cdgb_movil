import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings_repository.dart';

/// Altas, cambios y bajas de las listas de referencia. La lista
/// se recarga también tras un error, para ver qué quedó antes de repetir.
class CatalogSettingsActions extends SubmissionNotifier {
  CatalogSettingsRepository get _repository =>
      ref.read(catalogSettingsRepositoryProvider);

  /// Crea el registro (sin [id]) o lo actualiza.
  Future<bool> save(CatalogDraft draft, {int? id}) =>
      _write(draft.kind, () => _repository.save(draft, id: id));

  Future<bool> delete(CatalogKind kind, int id) =>
      _write(kind, () => _repository.delete(kind, id));

  Future<bool> _write(CatalogKind kind, Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    final done = await run(action);
    if (ref.mounted) {
      switch (kind) {
        case CatalogKind.categories:
          ref
            ..invalidate(categorySearchProvider)
            ..invalidate(categoryByIdProvider);
        case CatalogKind.units:
          ref
            ..invalidate(unitSearchProvider)
            ..invalidate(unitByIdProvider);
        case CatalogKind.classifications:
          ref
            ..invalidate(classificationSearchProvider)
            ..invalidate(classificationByIdProvider);
        case CatalogKind.presentations:
          ref
            ..invalidate(allPresentationsProvider)
            ..invalidate(presentationsProvider);
      }
      // Las fichas de producto muestran estos nombres.
      ref.invalidate(productDetailProvider);
    }
    return done;
  }
}

final NotifierProvider<CatalogSettingsActions, SubmissionState>
catalogSettingsActionsProvider =
    NotifierProvider.autoDispose<CatalogSettingsActions, SubmissionState>(
      CatalogSettingsActions.new,
    );
