import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const temperatureUnit = '°C';
const humidityUnit = '%';

/// Tipos de zona que acepta el servidor, con su nombre.
Map<String, String> zoneTypeLabels(AppLocalizations l10n) => {
  'ambient': l10n.zoneTypeAmbient,
  'cold': l10n.zoneTypeCold,
  'frozen': l10n.zoneTypeFrozen,
  'controlled': l10n.zoneTypeControlled,
};

/// Condiciones que debe cumplir una zona.
String zoneConditions(AppLocalizations l10n, Zone zone) {
  String range(double? min, double? max, String unit) {
    if (min == null && max == null) return l10n.zoneNoRange;
    if (min == null) return '≤ ${AppFormat.decimal(max!)} $unit';
    if (max == null) return '≥ ${AppFormat.decimal(min)} $unit';
    return '${AppFormat.decimal(min)}–${AppFormat.decimal(max)} $unit';
  }

  return l10n.zoneConditions(
    range(zone.tempMin, zone.tempMax, temperatureUnit),
    range(zone.humidityMin, zone.humidityMax, humidityUnit),
  );
}
