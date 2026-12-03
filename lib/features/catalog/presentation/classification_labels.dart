import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

String classificationFlagLabel(
  AppLocalizations l10n,
  ClassificationFlag flag,
) => switch (flag) {
  ClassificationFlag.sanitaryRegistration => l10n.flagSanitaryRegistration,
  ClassificationFlag.concentration => l10n.flagConcentration,
  ClassificationFlag.riskLevel => l10n.flagRiskLevel,
  ClassificationFlag.pharmaFields => l10n.flagPharmaFields,
  ClassificationFlag.deviceFields => l10n.flagDeviceFields,
  ClassificationFlag.labBrand => l10n.flagLabBrand,
};
