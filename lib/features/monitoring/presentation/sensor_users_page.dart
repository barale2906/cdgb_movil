import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/check_list.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_users.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Quiénes pueden ver y operar un equipo de monitoreo.
class SensorUsersPage extends ConsumerWidget {
  const SensorUsersPage({required this.sensorId, super.key});

  final int sensorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sensor = ref.watch(sensorProvider(sensorId));
    final users = ref.watch(sensorUsersProvider(sensorId));
    return FormPage(
      title: l10n.sensorUsers,
      sources: [sensor, users],
      onRetry: () => ref
        ..invalidate(sensorsProvider)
        ..invalidate(sensorUsersProvider(sensorId)),
      builder: (_) => _UsersForm(
        sensorId: sensorId,
        sensorName: sensor.requireValue.name,
        users: users.requireValue,
      ),
    );
  }
}

class _UsersForm extends ConsumerStatefulWidget {
  const _UsersForm({
    required this.sensorId,
    required this.sensorName,
    required this.users,
  });

  final int sensorId;
  final String sensorName;
  final SensorUsers users;

  @override
  ConsumerState<_UsersForm> createState() => _UsersFormState();
}

class _UsersFormState extends ConsumerState<_UsersForm> {
  late Set<int> _selected = {...widget.users.assigned};

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final before = widget.users.assigned;
    final saved = await ref
        .read(sensorUsersControllerProvider.notifier)
        .save(
          widget.sensorId,
          grant: _selected.difference(before),
          revoke: before.difference(_selected),
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.userAssignmentSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WriteForm(
      submission: ref.watch(sensorUsersControllerProvider),
      submitLabel: l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        Text(widget.sensorName, style: Theme.of(context).textTheme.titleMedium),
        Text(l10n.sensorUsersHelp),
        CheckList(
          items: [
            for (final user in widget.users.all)
              (id: user.id, title: user.name, subtitle: user.email),
          ],
          selected: _selected,
          onChanged: (value) => setState(() => _selected = value),
        ),
      ],
    );
  }
}
