import 'package:flutter/material.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Contraseña nueva, oculta salvo que se pida verla. Si no es obligatoria,
/// dejarla vacía conserva la actual.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.isRequired,
    super.key,
    this.errorText,
  });

  static const minLength = 8;

  final TextEditingController controller;
  final bool isRequired;
  final String? errorText;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: l10n.userPassword,
        helperText: widget.isRequired ? null : l10n.userPasswordKeep,
        helperMaxLines: 3,
        errorText: widget.errorText,
        suffixIcon: IconButton(
          tooltip: _hidden ? l10n.userPasswordShow : l10n.userPasswordHide,
          icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: (value) {
        final text = value ?? '';
        if (text.isEmpty) {
          return widget.isRequired ? l10n.validationRequired : null;
        }
        return text.length < PasswordField.minLength
            ? l10n.userPasswordShort('${PasswordField.minLength}')
            : null;
      },
    );
  }
}
