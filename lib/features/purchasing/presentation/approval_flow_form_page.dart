import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/purchasing/application/approval_flows.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow_repository.dart';
import 'package:sga_bojanini/features/purchasing/presentation/approval_steps_field.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [flowId]) o editar un flujo de aprobación.
class ApprovalFlowFormPage extends ConsumerWidget {
  const ApprovalFlowFormPage({super.key, this.flowId});

  final int? flowId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = flowId;
    final roles = ref.watch(rolesProvider);
    final current = id == null ? null : ref.watch(approvalFlowProvider(id));
    return FormPage(
      title: id == null ? l10n.approvalNew : l10n.approvalEditTitle,
      sources: [roles, ?current],
      onRetry: () => ref
        ..invalidate(rolesProvider)
        ..invalidate(approvalFlowProvider),
      builder: (_) =>
          _FlowForm(flow: current?.value, roles: roles.requireValue),
    );
  }
}

class _FlowForm extends ConsumerStatefulWidget {
  const _FlowForm({required this.roles, this.flow});

  final ApprovalFlow? flow;
  final List<Role> roles;

  @override
  ConsumerState<_FlowForm> createState() => _FlowFormState();
}

class _FlowFormState extends ConsumerState<_FlowForm> {
  late final _name = TextEditingController(text: widget.flow?.name);
  late final _minimum = TextEditingController(
    text: AppFormat.plain(widget.flow?.minimumAmount),
  );
  late bool _active = widget.flow?.isActive ?? true;
  late List<StepEntry> _steps = [
    for (final step in widget.flow?.steps ?? const <ApprovalStep>[])
      StepEntry(roleId: step.roleId, isRequired: step.isRequired),
    if (widget.flow == null) StepEntry(),
  ];

  @override
  void dispose() {
    _name.dispose();
    _minimum.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final flow = widget.flow;
    final saved = await ref
        .read(approvalFlowActionsProvider.notifier)
        .save(
          ApprovalFlowDraft(
            name: _name.text.trim(),
            isActive: _active,
            minimumAmount: AppFormat.parseDecimal(_minimum.text),
            entityType: flow?.entityType ?? 'purchase_order',
            otherConditions: flow?.conditions ?? const {},
            steps: [
              for (final step in _steps)
                (roleId: step.roleId!, isRequired: step.isRequired),
            ],
          ),
          id: flow?.id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      flow == null ? l10n.approvalCreated : l10n.approvalUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(approvalFlowActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.flow == null ? l10n.approvalCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 255,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _minimum,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.approvalMinimum,
            helperText: l10n.approvalMinimumHelp,
            helperMaxLines: 3,
          ),
          validator: optionalNumber(l10n, min: 0),
        ),
        ApprovalStepsField(
          steps: _steps,
          roles: widget.roles,
          onChanged: (steps) => setState(() => _steps = steps),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.approvalActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
