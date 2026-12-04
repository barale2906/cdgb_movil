import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Marco común de los diálogos de captura: campos, validación y botones
/// apilados a todo el ancho.
class FormDialog extends StatelessWidget {
  const FormDialog({
    required this.title,
    required this.formKey,
    required this.confirmLabel,
    required this.onConfirm,
    required this.children,
    super.key,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
      actionsPadding: const EdgeInsets.all(AppSpacing.md),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        BojaniButton(label: confirmLabel, onPressed: onConfirm),
        const SizedBox(height: AppSpacing.sm),
        BojaniButton(
          label: l10n.actionCancel,
          kind: BojaniButtonKind.tertiary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
