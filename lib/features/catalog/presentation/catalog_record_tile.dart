import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_actions.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

enum _RecordOption { edit, delete }

/// Una categoría, unidad o clasificación, con sus acciones según permisos.
class CatalogRecordTile extends ConsumerWidget {
  const CatalogRecordTile({
    required this.kind,
    required this.id,
    required this.title,
    required this.deleteTitle,
    required this.deleteMessage,
    required this.deletedMessage,
    super.key,
    this.subtitle,
    this.isActive = true,
  });

  final CatalogKind kind;
  final int id;
  final String title;
  final String? subtitle;
  final bool isActive;
  final String deleteTitle;
  final String deleteMessage;
  final String deletedMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(catalogSettingsActionsProvider).isSubmitting;
    final options = {
      if (permissions.canAll(catalogEditPermissions))
        _RecordOption.edit: l10n.recordEdit,
      if (permissions.can(catalogDeletePermission))
        _RecordOption.delete: l10n.recordDelete,
    };
    final details = subtitle;
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(title),
        subtitle: details == null && isActive
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (details != null) Text(details),
                  if (!isActive)
                    StatusChip(
                      label: l10n.statusInactive,
                      kind: StatusKind.error,
                    ),
                ],
              ),
        trailing: options.isEmpty
            ? null
            : PopupMenuButton<_RecordOption>(
                tooltip: l10n.recordOptions(title),
                enabled: !busy,
                onSelected: (option) => unawaited(switch (option) {
                  _RecordOption.edit => context.push(
                    CatalogSettingsPaths.edit(kind, id),
                  ),
                  _RecordOption.delete => _delete(context, ref),
                }),
                itemBuilder: (_) => [
                  for (final entry in options.entries)
                    PopupMenuItem(value: entry.key, child: Text(entry.value)),
                ],
              ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: deleteTitle,
      message: deleteMessage,
      confirmLabel: deleteTitle,
      write: () =>
          ref.read(catalogSettingsActionsProvider.notifier).delete(kind, id),
      error: () => ref.read(catalogSettingsActionsProvider).error,
      done: deletedMessage,
      timeoutWarning: l10n.writeMaybeSaved,
    );
  }
}
