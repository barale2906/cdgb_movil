import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

typedef TextValidator = String? Function(String? value);

/// El campo no puede quedar vacío.
TextValidator requiredText(AppLocalizations l10n) =>
    (value) => (value ?? '').trim().isEmpty ? l10n.validationRequired : null;

/// Número opcional (admite coma decimal), con límites y, si se da [atLeast],
/// no menor que ese otro valor.
TextValidator optionalNumber(
  AppLocalizations l10n, {
  double? min,
  double? max,
  String Function()? atLeast,
}) => (value) {
  if ((value ?? '').trim().isEmpty) return null;
  final number = AppFormat.parseDecimal(value);
  if (number == null) return l10n.validationNumber;
  if (min != null && number < min) {
    return l10n.validationMin(AppFormat.decimal(min));
  }
  if (max != null && number > max) {
    return l10n.validationMax(AppFormat.decimal(max));
  }
  final floor = AppFormat.parseDecimal(atLeast?.call());
  return floor != null && number < floor ? l10n.validationMaxBelowMin : null;
};

/// Número entero opcional, con mínimo y, si se da [atLeast], no menor que
/// ese otro valor.
TextValidator optionalInteger(
  AppLocalizations l10n, {
  int? min,
  String Function()? atLeast,
}) => (value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return null;
  final number = int.tryParse(text);
  if (number == null) return l10n.validationInteger;
  if (min != null && number < min) return l10n.validationMin('$min');
  final floor = int.tryParse(atLeast?.call().trim() ?? '');
  return floor != null && number < floor ? l10n.validationMaxBelowMin : null;
};

/// Correo opcional con forma `algo@dominio.ext`.
TextValidator optionalEmail(AppLocalizations l10n) => (value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return null;
  return _email.hasMatch(text) ? null : l10n.validationEmail;
};

final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Texto sin espacios sobrantes, o `null` si quedó vacío.
String? blankToNull(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}
