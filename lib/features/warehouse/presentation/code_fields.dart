import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const _nameLength = 255;
const _codeLength = 50;

/// Texto del nombre y el código de un elemento del almacén.
class CodeInput {
  CodeInput({String? name, String? code})
    : name = TextEditingController(text: name),
      code = TextEditingController(text: code);

  final TextEditingController name;
  final TextEditingController code;

  /// El código escrito o, sin él, el que se genera a partir del nombre.
  String get effectiveCode =>
      blankToNull(code.text) ?? codeFromName(name.text.trim());

  void dispose() {
    name.dispose();
    code.dispose();
  }
}

/// Campos nombre y código. [takenCodes] son los códigos de sus hermanos aún
/// sin guardar: el servidor no admite repetirlos.
class CodeFields extends StatelessWidget {
  const CodeFields({
    required this.input,
    super.key,
    this.takenCodes = const [],
    this.nameError,
    this.codeError,
  });

  final CodeInput input;
  final Iterable<String> takenCodes;
  final String? nameError;
  final String? codeError;

  bool _isTaken(String code) =>
      takenCodes.any((taken) => taken.toUpperCase() == code.toUpperCase());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? repeated() => _isTaken(input.effectiveCode)
        ? l10n.codeRepeated(input.effectiveCode)
        : null;

    return Column(
      spacing: AppSpacing.md,
      children: [
        TextFormField(
          controller: input.name,
          maxLength: _nameLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: nameError,
            errorMaxLines: 3,
          ),
          // Con un código escrito, la repetición se señala en el código.
          validator: (value) =>
              requiredText(l10n)(value) ??
              (blankToNull(input.code.text) == null ? repeated() : null),
        ),
        TextFormField(
          controller: input.code,
          maxLength: _codeLength,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldCode,
            helperText: l10n.codeFromNameHelp,
            helperMaxLines: 3,
            errorText: codeError,
            errorMaxLines: 3,
          ),
          validator: (value) =>
              blankToNull(value ?? '') == null ? null : repeated(),
        ),
      ],
    );
  }
}
