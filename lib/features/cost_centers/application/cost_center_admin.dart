import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/catalog/cost_center.dart';
import 'package:sga_bojanini/core/catalog/cost_center_providers.dart';
import 'package:sga_bojanini/core/clinical/clinical_template.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_centers_providers.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_admin_repository.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_centers_repository.dart';
import 'package:sga_bojanini/features/cost_centers/data/medical_service_node.dart';

/// Todos los centros de costo, incluidos los inactivos.
final FutureProviderFamily<List<CostCenter>, String> allCostCenterListProvider =
    FutureProvider.autoDispose.family<List<CostCenter>, String>(
      (ref, search) => ref
          .watch(costCenterRepositoryProvider)
          .list(search: search, activeOnly: false),
    );

/// Árbol completo, incluidos los inactivos, para administrarlo.
final FutureProvider<List<MedicalServiceNode>> fullServiceTreeProvider =
    FutureProvider.autoDispose<List<MedicalServiceNode>>(
      (ref) =>
          ref.watch(serviceCatalogRepositoryProvider).tree(activeOnly: false),
    );

final FutureProvider<List<ClinicalTemplate>> templateListProvider =
    FutureProvider.autoDispose<List<ClinicalTemplate>>(
      (ref) => ref.watch(costCenterAdminRepositoryProvider).templates(),
    );

final FutureProviderFamily<ClinicalTemplate, int> templateProvider =
    FutureProvider.autoDispose.family<ClinicalTemplate, int>(
      (ref, id) => ref.watch(costCenterAdminRepositoryProvider).template(id),
    );

/// Escrituras de la sección. Las listas se recargan también tras un error,
/// para ver qué quedó antes de repetir.
class CostCenterActions extends SubmissionNotifier {
  Future<bool> write(
    Future<void> Function(CostCenterAdminRepository repository) action,
  ) async {
    if (state.isSubmitting) return false;
    final done = await run(
      () => action(ref.read(costCenterAdminRepositoryProvider)),
    );
    if (ref.mounted) {
      ref
        ..invalidate(costCenterListProvider)
        ..invalidate(allCostCenterListProvider)
        ..invalidate(serviceTreeProvider)
        ..invalidate(fullServiceTreeProvider)
        ..invalidate(procedurePricesProvider)
        ..invalidate(templateListProvider)
        ..invalidate(templateProvider);
    }
    return done;
  }
}

final NotifierProvider<CostCenterActions, SubmissionState>
costCenterActionsProvider =
    NotifierProvider.autoDispose<CostCenterActions, SubmissionState>(
      CostCenterActions.new,
    );
