import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/features/clinical/presentation/record_edit_page.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Abrir la edición del registro, solo con `registros_procedimientos.editar`.
class EditRecordButton extends ConsumerWidget {
  const EditRecordButton({required this.recordId, super.key});

  final int recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(
      permissionServiceProvider.select((p) => p.can(recordEditPermission)),
    );
    if (!allowed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BojaniButton(
        label: AppLocalizations.of(context).clinicalRecordEdit,
        icon: Icons.edit_outlined,
        kind: BojaniButtonKind.secondary,
        onPressed: () => unawaited(
          context.push(RecordEditPage.pathFor(recordId)),
        ),
      ),
    );
  }
}
