import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/files/file_picker_gateway.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/attachment_source_sheet.dart';
import 'package:sga_bojanini/features/auth/application/validators.dart';
import 'package:sga_bojanini/features/purchasing/presentation/form_dialog.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Tipos de adjunto que acepta el envío a contabilidad.
const List<String> accountingExtensions = [
  ...DevicePickerGateway.documentExtensions,
  'xlsx',
  'xls',
  'doc',
  'docx',
];

typedef AccountingMail = ({
  List<String> recipients,
  List<PickedFile> attachments,
});

/// Destinatarios y adjuntos del correo a contabilidad. `null` si se cancela.
Future<AccountingMail?> askAccountingMail(BuildContext context) =>
    showDialog<AccountingMail>(
      context: context,
      builder: (_) => const _AccountingDialog(),
    );

class _AccountingDialog extends ConsumerStatefulWidget {
  const _AccountingDialog();

  @override
  ConsumerState<_AccountingDialog> createState() => _AccountingDialogState();
}

class _AccountingDialogState extends ConsumerState<_AccountingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _recipients = TextEditingController();
  List<PickedFile> _attachments = const [];

  @override
  void dispose() {
    _recipients.dispose();
    super.dispose();
  }

  List<String> get _parsed => _recipients.text
      .split(RegExp(r'[,;\s]+'))
      .where((email) => email.isNotEmpty)
      .toList();

  Future<void> _attach() async {
    final file = await pickAttachment(
      context,
      ref,
      extensions: accountingExtensions,
      fileLabel: AppLocalizations.of(context).accountingFile,
    );
    if (file == null || !mounted) return;
    setState(() {
      _attachments = [
        for (final other in _attachments)
          if (other.name != file.name) other,
        file,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormDialog(
      title: l10n.expenseAccountingTitle,
      formKey: _formKey,
      confirmLabel: l10n.sendEmailAction,
      onConfirm: () {
        if (!(_formKey.currentState?.validate() ?? false)) return;
        Navigator.of(
          context,
        ).pop((recipients: _parsed, attachments: _attachments));
      },
      children: [
        TextFormField(
          controller: _recipients,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l10n.fieldRecipients),
          validator: (_) {
            final emails = _parsed;
            final valid =
                emails.isNotEmpty &&
                emails.every((e) => Validators.email(l10n, e) == null);
            return valid ? null : l10n.validationEmails;
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final file in _attachments)
          Row(
            children: [
              Expanded(child: Text(file.name)),
              IconButton(
                tooltip: l10n.accountingRemoveFile(file.name),
                icon: const Icon(Icons.close),
                onPressed: () => setState(
                  () => _attachments = [
                    for (final other in _attachments)
                      if (other != file) other,
                  ],
                ),
              ),
            ],
          ),
        TextButton.icon(
          onPressed: () => unawaited(_attach()),
          icon: const Icon(Icons.attach_file),
          label: Text(l10n.accountingAttach),
        ),
      ],
    );
  }
}
