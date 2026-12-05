import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/sites/site.dart';
import 'package:sga_bojanini/core/sites/site_providers.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Baja confirmada de una sede. El servidor la rechaza si aún tiene
/// almacenes, activos o sitios, y se muestra su motivo.
Future<bool> confirmSiteDelete(BuildContext context, WidgetRef ref, Site site) {
  final l10n = AppLocalizations.of(context);
  return confirmAndWrite(
    context,
    ref,
    title: l10n.siteDelete,
    message: l10n.recordDeleteConfirm(site.name),
    confirmLabel: l10n.siteDelete,
    write: () => ref.read(siteActionsProvider.notifier).delete(site.id),
    error: () => ref.read(siteActionsProvider).error,
    done: l10n.siteDeleted,
    timeoutWarning: l10n.writeMaybeSaved,
  );
}
