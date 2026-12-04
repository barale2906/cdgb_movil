/// Rutas de los flujos de aprobación.
abstract final class ApprovalFlowPaths {
  static const flows = '/purchasing/approval-flows';
  static const newFlow = '$flows/new';

  static String edit(int id) => '$flows/$id/edit';
}
