import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/attachment_source_sheet.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_document_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Soportes de un mantenimiento: ver, compartir y adjuntar (fotos, reporte
/// del servicio…). Quedan también entre los documentos del activo.
class MaintenanceSupportsSection extends ConsumerWidget {
  const MaintenanceSupportsSection({required this.item, super.key});

  final AssetMaintenance item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final assetId = item.asset?.id;
    if (assetId == null) return const SizedBox.shrink();
    final canUpload =
        item.status != MaintenanceStatus.cancelled &&
        ref.watch(permissionServiceProvider).can('activos_documentos.cargar');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.maintenanceSupports,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (item.documents.isEmpty)
          Text(l10n.maintenanceSupportsEmpty)
        else
          for (final document in item.documents)
            AssetDocumentTile(assetId: assetId, document: document),
        if (canUpload) ...[
          const SizedBox(height: AppSpacing.sm),
          BojaniButton(
            label: l10n.maintenanceSupportAdd,
            icon: Icons.attach_file,
            kind: BojaniButtonKind.secondary,
            onPressed: () => unawaited(_add(context, ref, assetId)),
          ),
        ],
      ],
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref, int assetId) async {
    final file = await pickAttachment(context, ref);
    if (file == null || !context.mounted) return;
    await context.push(
      '/assets/$assetId/documents/new?maintenance=${item.id}',
      extra: file,
    );
  }
}
