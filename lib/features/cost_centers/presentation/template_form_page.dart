import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/clinical/clinical_template.dart';
import 'package:sga_bojanini/core/utils/clinical_text.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_drafts.dart';
import 'package:sga_bojanini/features/cost_centers/data/medical_service_node.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [templateId]) o editar una plantilla de evolución.
class TemplateFormPage extends ConsumerWidget {
  const TemplateFormPage({super.key, this.templateId});

  final int? templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = templateId;
    final current = id == null ? null : ref.watch(templateProvider(id));
    final tree = id == null ? ref.watch(fullServiceTreeProvider) : null;
    return FormPage(
      title: id == null ? l10n.templateNew : l10n.templateEditTitle,
      sources: [?current, ?tree],
      onRetry: () => ref
        ..invalidate(templateProvider)
        ..invalidate(fullServiceTreeProvider),
      builder: (_) => _TemplateForm(
        template: current?.value,
        services: tree?.value ?? const [],
      ),
    );
  }
}

class _TemplateForm extends ConsumerStatefulWidget {
  const _TemplateForm({required this.services, this.template});

  final ClinicalTemplate? template;
  final List<MedicalServiceNode> services;

  @override
  ConsumerState<_TemplateForm> createState() => _TemplateFormState();
}

class _TemplateFormState extends ConsumerState<_TemplateForm> {
  late final _title = TextEditingController(text: widget.template?.title);
  late final String _originalText = ClinicalText.fromHtml(
    widget.template?.content,
  );
  late final _content = TextEditingController(text: _originalText);
  int? _serviceId;
  late bool _active = widget.template?.isActive ?? true;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  /// Si el texto no cambió se devuelve el HTML original, para no perder el
  /// formato aplicado en el web.
  String get _html => _content.text == _originalText && widget.template != null
      ? widget.template!.content
      : ClinicalText.toHtml(_content.text);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.template?.id;
    final draft = TemplateDraft(
      serviceId: id == null ? _serviceId : null,
      title: _title.text.trim(),
      content: _html,
      isActive: id == null ? null : _active,
    );
    final saved = await ref
        .read(costCenterActionsProvider.notifier)
        .write((repository) => repository.saveTemplate(draft, id: id));
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.templateCreated : l10n.templateUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(costCenterActionsProvider);
    final template = widget.template;
    return WriteForm(
      submission: submission,
      submitLabel: template == null ? l10n.templateCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        if (template == null)
          OptionDropdown<int>(
            label: l10n.templateService,
            options: {
              for (final service in widget.services) ...{
                service.id: service.name,
                for (final procedure in service.children)
                  procedure.id: '${service.name} › ${procedure.name}',
              },
            },
            value: _serviceId,
            onChanged: (value) => setState(() => _serviceId = value),
            validator: (value) =>
                value == null ? l10n.validationRequired : null,
          )
        else if (template.medicalServiceName case final service?)
          InputDecorator(
            decoration: InputDecoration(labelText: l10n.templateService),
            child: Text(service),
          ),
        TextFormField(
          controller: _title,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.templateTitle),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _content,
          minLines: 6,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.templateContent,
            helperText: template == null ? null : l10n.templateFormatWarning,
            helperMaxLines: 4,
          ),
          validator: (value) =>
              ClinicalText.hasText(value) ? null : l10n.validationRequired,
        ),
        if (template != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.templateActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}
