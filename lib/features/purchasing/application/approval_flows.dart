import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow_repository.dart';

const approvalViewPermission = 'ordenes_compra.ver';
const approvalManagePermission = 'ordenes_compra.aprobar';

final FutureProvider<List<ApprovalFlow>> approvalFlowsProvider =
    FutureProvider.autoDispose<List<ApprovalFlow>>(
      (ref) => ref.watch(approvalFlowRepositoryProvider).flows(),
    );

final FutureProviderFamily<ApprovalFlow, int> approvalFlowProvider =
    FutureProvider.autoDispose.family<ApprovalFlow, int>(
      (ref, id) => ref.watch(approvalFlowRepositoryProvider).flow(id),
    );

/// Escrituras de flujos de aprobación. Las listas se recargan también tras un
/// error, para ver qué quedó antes de repetir.
class ApprovalFlowActions extends SubmissionNotifier {
  Future<bool> save(ApprovalFlowDraft draft, {int? id}) => _write(
    () => ref.read(approvalFlowRepositoryProvider).save(draft, id: id),
  );

  Future<bool> delete(int id) =>
      _write(() => ref.read(approvalFlowRepositoryProvider).delete(id));

  Future<bool> _write(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    final done = await run(action);
    if (ref.mounted) {
      ref
        ..invalidate(approvalFlowsProvider)
        ..invalidate(approvalFlowProvider);
    }
    return done;
  }
}

final NotifierProvider<ApprovalFlowActions, SubmissionState>
approvalFlowActionsProvider =
    NotifierProvider.autoDispose<ApprovalFlowActions, SubmissionState>(
      ApprovalFlowActions.new,
    );
