import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_drafts.dart';
import 'package:sga_bojanini/features/cost_centers/data/medical_service_node.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear o editar un servicio o un procedimiento. Con [parentId] se crea un
/// procedimiento de ese servicio.
class ServiceFormPage extends ConsumerWidget {
  const ServiceFormPage({super.key, this.serviceId, this.parentId});

  final int? serviceId;
  final int? parentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = serviceId;
    final tree = ref.watch(fullServiceTreeProvider);
    final current = id == null
        ? null
        : tree.whenData((services) => findService(services, id));
    final isProcedure = current?.value?.isProcedure ?? parentId != null;
    final title = switch ((id == null, isProcedure)) {
      (true, true) => l10n.procedureNew,
      (true, false) => l10n.serviceNew,
      (false, true) => l10n.procedureEditTitle,
      (false, false) => l10n.serviceEditTitle,
    };
    return FormPage(
      title: title,
      sources: [tree, ?current],
      onRetry: () => ref.invalidate(fullServiceTreeProvider),
      builder: (_) => _ServiceForm(
        service: current?.value,
        parentId: current?.value?.parentId ?? parentId,
        services: tree.requireValue,
      ),
    );
  }
}

class _ServiceForm extends ConsumerStatefulWidget {
  const _ServiceForm({
    required this.services,
    this.service,
    this.parentId,
  });

  final MedicalServiceNode? service;
  final int? parentId;
  final List<MedicalServiceNode> services;

  @override
  ConsumerState<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends ConsumerState<_ServiceForm> {
  late final _name = TextEditingController(text: widget.service?.name);
  late final _code = TextEditingController(text: widget.service?.code);
  late final _external = TextEditingController(
    text: widget.service?.externalCode,
  );
  late final _description = TextEditingController(
    text: widget.service?.description,
  );
  late int? _parentId = widget.parentId;
  late bool _active = widget.service?.isActive ?? true;

  bool get _isProcedure =>
      widget.service?.isProcedure ?? widget.parentId != null;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _external.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.service?.id;
    final draft = ServiceDraft(
      code: _code.text.trim(),
      name: _name.text.trim(),
      parentId: _isProcedure ? _parentId : null,
      externalCode: blankToNull(_external.text),
      description: blankToNull(_description.text),
      isActive: _active,
    );
    final saved = await ref
        .read(costCenterActionsProvider.notifier)
        .write((repository) => repository.saveService(draft, id: id));
    if (!saved || !mounted) return;
    AppSnackbar.show(context, _savedMessage(l10n, isNew: id == null));
    context.pop();
  }

  String _savedMessage(AppLocalizations l10n, {required bool isNew}) =>
      switch ((isNew, _isProcedure)) {
        (true, true) => l10n.procedureCreated,
        (true, false) => l10n.serviceCreated,
        (false, true) => l10n.procedureUpdated,
        (false, false) => l10n.serviceUpdated,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(costCenterActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.service != null
          ? l10n.actionSave
          : _isProcedure
          ? l10n.procedureCreate
          : l10n.serviceCreate,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        if (_isProcedure)
          OptionDropdown<int>(
            label: l10n.procedureParent,
            options: {
              for (final service in widget.services) service.id: service.name,
            },
            value: _parentId,
            onChanged: (value) => setState(() => _parentId = value),
            validator: (value) =>
                value == null ? l10n.validationRequired : null,
          ),
        TextFormField(
          controller: _name,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _code,
          maxLength: 20,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldCode,
            errorText: submission.fieldError('code'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _external,
          maxLength: 20,
          decoration: InputDecoration(
            labelText: l10n.serviceExternalCode,
            errorText: submission.fieldError('external_code'),
          ),
        ),
        LabeledTextField(
          label: l10n.fieldDescription,
          controller: _description,
          maxLines: 3,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            _isProcedure ? l10n.procedureActive : l10n.serviceActive,
          ),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
