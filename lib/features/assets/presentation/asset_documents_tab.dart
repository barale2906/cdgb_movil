import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/attachment_source_sheet.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/assets/application/documents_providers.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_document_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Documentos del activo: ver/compartir, agregar (cámara, galería o archivo)
/// y eliminar según permisos.
class AssetDocumentsTab extends ConsumerWidget {
  const AssetDocumentsTab({required this.assetId, super.key});

  final int assetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final documents = ref.watch(assetDocumentsProvider(assetId));
    final canUpload = ref
        .watch(permissionServiceProvider)
        .can('activos_documentos.cargar');
    return Column(
      children: [
        Expanded(
          child: documents.when(
            loading: () => const SkeletonList(),
            error: (error, _) => ErrorState(
              error: error,
              onRetry: () => ref.invalidate(assetDocumentsProvider(assetId)),
            ),
            data: (items) => RefreshIndicator(
              onRefresh: () =>
                  ref.refresh(assetDocumentsProvider(assetId).future),
              child: items.isEmpty
                  ? ListView(
                      children: [
                        EmptyState(
                          icon: Icons.folder_open_outlined,
                          message: l10n.assetDocumentsEmpty,
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: items.length,
                      itemBuilder: (_, index) => AssetDocumentTile(
                        assetId: assetId,
                        document: items[index],
                        showMaintenanceTag: true,
                      ),
                    ),
            ),
          ),
        ),
        if (canUpload)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: BojaniButton(
              label: l10n.assetDocumentAdd,
              icon: Icons.add,
              onPressed: () => unawaited(_chooseSource(context, ref)),
            ),
          ),
      ],
    );
  }

  Future<void> _chooseSource(BuildContext context, WidgetRef ref) async {
    final file = await pickAttachment(context, ref);
    if (file == null || !context.mounted) return;
    await context.push('/assets/$assetId/documents/new', extra: file);
  }
}
