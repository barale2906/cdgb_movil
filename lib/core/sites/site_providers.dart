import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/sites/site.dart';
import 'package:sga_bojanini/core/sites/site_repository.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';

/// Sube con cada cambio en las sedes o sus sitios. Quien los muestra la
/// observa y se recarga, sin conocer la pantalla que los edita.
class SitesRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final sitesRevisionProvider = NotifierProvider<SitesRevision, int>(
  SitesRevision.new,
);

/// Última sede creada, para dejarla elegida al volver de la gestión.
class CreatedSite extends Notifier<int?> {
  @override
  int? build() => null;

  void clear() => state = null;

  void record(int? id) => state = id ?? state;
}

final createdSiteProvider = NotifierProvider<CreatedSite, int?>(
  CreatedSite.new,
);

Future<List<Site>> _fetch(Ref ref, {String search = '', bool all = false}) {
  ref.watch(sitesRevisionProvider);
  return ref
      .watch(siteRepositoryProvider)
      .list(search: search, activeOnly: !all);
}

/// Sedes y sitios activos.
final FutureProvider<List<Site>> siteListProvider =
    FutureProvider.autoDispose<List<Site>>(_fetch);

/// Todas las sedes y sitios, incluidos los inactivos.
final FutureProvider<List<Site>> allSiteListProvider =
    FutureProvider.autoDispose<List<Site>>((ref) => _fetch(ref, all: true));

final FutureProviderFamily<List<Site>, String> siteSearchProvider =
    FutureProvider.autoDispose.family<List<Site>, String>(
      (ref, search) => _fetch(ref, search: search),
    );

final FutureProviderFamily<List<Site>, String> allSiteSearchProvider =
    FutureProvider.autoDispose.family<List<Site>, String>(
      (ref, search) => _fetch(ref, search: search, all: true),
    );

/// Escrituras de sedes. Las listas se recargan también tras un error, para ver
/// qué quedó antes de repetir.
class SiteActions extends SubmissionNotifier {
  SiteRepository get _repository => ref.read(siteRepositoryProvider);

  Future<bool> save(SiteDraft draft, {int? id}) => _write(() async {
    final saved = await _repository.save(draft, id: id);
    if (id == null && ref.mounted) {
      ref.read(createdSiteProvider.notifier).record(saved);
    }
  });

  Future<bool> delete(int id) => _write(() => _repository.delete(id));

  Future<bool> _write(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    final done = await run(action);
    if (ref.mounted) ref.read(sitesRevisionProvider.notifier).bump();
    return done;
  }
}

final NotifierProvider<SiteActions, SubmissionState> siteActionsProvider =
    NotifierProvider.autoDispose<SiteActions, SubmissionState>(SiteActions.new);
