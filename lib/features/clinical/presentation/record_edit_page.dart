import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/clock/clock.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/clinical/application/clinical_providers.dart';
import 'package:sga_bojanini/features/clinical/presentation/record_edit_form.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const recordEditPermission = 'registros_procedimientos.editar';

/// Corregir un registro de procedimiento.
class RecordEditPage extends ConsumerWidget {
  const RecordEditPage({required this.recordId, super.key});

  static String pathFor(int id) => '/clinical-records/records/$id/edit';

  final int recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = procedureRecordProvider(recordId);
    final record = ref.watch(provider);
    return FormPage(
      title: AppLocalizations.of(context).clinicalRecordEdit,
      sources: [record],
      onRetry: () => ref.invalidate(provider),
      builder: (_) => RecordEditForm(
        record: record.requireValue,
        today: ColombiaTime.now(ref.read(clockProvider)),
        pickerPath: '${GoRouterState.of(context).uri.path}/service',
      ),
    );
  }
}
