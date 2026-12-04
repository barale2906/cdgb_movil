import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/data/user_repository.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Almacenes o equipos de monitoreo que puede ver y operar un usuario.
class AssignmentPage extends ConsumerWidget {
  const AssignmentPage({required this.userId, required this.kind, super.key});

  final int userId;
  final AssignmentKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = assignmentProvider((userId: userId, kind: kind));
    final assignment = ref.watch(provider);
    final user = ref.watch(userProvider(userId));
    return FormPage(
      title: switch (kind) {
        AssignmentKind.warehouses => l10n.userWarehouses,
        AssignmentKind.sensors => l10n.userSensors,
      },
      sources: [user, assignment],
      onRetry: () => ref
        ..invalidate(userProvider(userId))
        ..invalidate(provider),
      builder: (_) => _AssignmentForm(
        userId: userId,
        userName: user.requireValue.name,
        kind: kind,
        assignment: assignment.requireValue,
      ),
    );
  }
}

class _AssignmentForm extends ConsumerStatefulWidget {
  const _AssignmentForm({
    required this.userId,
    required this.userName,
    required this.kind,
    required this.assignment,
  });

  final int userId;
  final String userName;
  final AssignmentKind kind;
  final Assignment assignment;

  @override
  ConsumerState<_AssignmentForm> createState() => _AssignmentFormState();
}

class _AssignmentFormState extends ConsumerState<_AssignmentForm> {
  late Set<int> _selected = {...widget.assignment.assigned};

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(adminActionsProvider.notifier)
        .users(
          (repository) => repository.assign(
            widget.userId,
            widget.kind,
            _selected.toList()..sort(),
          ),
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.userAssignmentSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = widget.assignment.available;
    return WriteForm(
      submission: ref.watch(adminActionsProvider),
      submitLabel: l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        Text(widget.userName, style: Theme.of(context).textTheme.titleMedium),
        Text(switch (widget.kind) {
          AssignmentKind.warehouses => l10n.userWarehousesHelp,
          AssignmentKind.sensors => l10n.userSensorsHelp,
        }),
        if (items.isEmpty) Text(l10n.userAssignmentEmpty),
        for (final item in items)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.name),
            subtitle: item.code == null ? null : Text(item.code!),
            value: _selected.contains(item.id),
            onChanged: (checked) => setState(
              () => _selected = checked ?? false
                  ? {..._selected, item.id}
                  : _selected.difference({item.id}),
            ),
          ),
      ],
    );
  }
}
