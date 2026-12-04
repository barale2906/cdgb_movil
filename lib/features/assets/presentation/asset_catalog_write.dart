import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/assets/application/asset_catalog_admin.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_repository.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Baja confirmada de un elemento de los catálogos de activos.
Future<bool> confirmAssetCatalogDelete(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String done,
  required Future<void> Function(AssetCatalogRepository) delete,
}) => confirmAndWrite(
  context,
  ref,
  title: title,
  message: message,
  confirmLabel: title,
  write: () => ref.read(assetCatalogActionsProvider.notifier).write(delete),
  error: () => ref.read(assetCatalogActionsProvider).error,
  done: done,
  timeoutWarning: AppLocalizations.of(context).writeMaybeSaved,
);
