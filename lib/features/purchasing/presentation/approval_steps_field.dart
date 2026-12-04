import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Un paso en edición.
@immutable
class StepEntry {
  StepEntry({this.roleId, this.isRequired = true}) : key = UniqueKey();

  const StepEntry._(this.key, this.roleId, {required this.isRequired});

  /// Identifica la fila aunque cambie de posición.
  final Key key;
  final int? roleId;
  final bool isRequired;

  StepEntry withRole(int? id) => StepEntry._(key, id, isRequired: isRequired);

  StepEntry withRequired({required bool value}) =>
      StepEntry._(key, roleId, isRequired: value);
}

/// Pasos de aprobación en orden; exige al menos uno.
class ApprovalStepsField extends StatelessWidget {
  const ApprovalStepsField({
    required this.steps,
    required this.roles,
    required this.onChanged,
    super.key,
  });

  final List<StepEntry> steps;
  final List<Role> roles;
  final ValueChanged<List<StepEntry>> onChanged;

  void _replace(int index, StepEntry entry) =>
      onChanged([...steps]..[index] = entry);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<void>(
      validator: (_) => steps.isEmpty ? l10n.approvalNeedsStep : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.approvalSteps,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final (index, step) in steps.indexed)
            Card(
              key: step.key,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(l10n.approvalStep(index + 1))),
                        IconButton(
                          tooltip: l10n.approvalRemoveStep(index + 1),
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              onChanged([...steps]..removeAt(index)),
                        ),
                      ],
                    ),
                    OptionDropdown<int>(
                      label: l10n.approvalRole,
                      options: {for (final role in roles) role.id: role.name},
                      value: step.roleId,
                      onChanged: (id) => _replace(index, step.withRole(id)),
                      validator: (id) =>
                          id == null ? l10n.validationRequired : null,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.approvalRequired),
                      value: step.isRequired,
                      onChanged: (value) =>
                          _replace(index, step.withRequired(value: value)),
                    ),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => onChanged([...steps, StepEntry()]),
            icon: const Icon(Icons.add),
            label: Text(l10n.approvalAddStep),
          ),
          if (field.errorText != null)
            Text(
              field.errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}
