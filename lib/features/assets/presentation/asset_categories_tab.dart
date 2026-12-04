import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/admin_list.dart';
import 'package:sga_bojanini/features/assets/application/asset_catalog_admin.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_write.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Categorías de activos, con alta, edición y baja según permisos.
class AssetCategoriesTab extends ConsumerWidget {
  const AssetCategoriesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canEdit = permissions.can(catalogEditPermission);
    final canDelete = permissions.can(catalogDeletePermission);
    final busy = ref.watch(assetCatalogActionsProvider).isSubmitting;
    return AdminList<AssetCategory>(
      activeProvider: categoryListProvider,
      allProvider: allCategoryListProvider,
      searchHint: l10n.assetCategoriesSearchHint,
      emptyMessage: l10n.assetCategoriesEmpty,
      canShowInactive: canEdit,
      newLabel: l10n.assetCategoryNew,
      onNew: permissions.can(catalogCreatePermission)
          ? () => unawaited(context.push(AssetCatalogPaths.newCategory))
          : null,
      titleOf: (category) => category.name,
      subtitleOf: (category) => [
        ?category.code,
        assetTypeLabel(l10n, category.assetType),
      ].join(' · '),
      isActive: (category) => category.isActive,
      trailingOf: (category) => canEdit || canDelete
          ? ActionMenu(
              tooltip: l10n.recordOptions(category.name),
              enabled: !busy,
              actions: [
                if (canEdit)
                  (
                    label: l10n.recordEdit,
                    run: () => context.push(
                      AssetCatalogPaths.editCategory(category.id),
                    ),
                  ),
                if (canDelete)
                  (
                    label: l10n.recordDelete,
                    run: () => confirmAssetCatalogDelete(
                      context,
                      ref,
                      title: l10n.assetCategoryDelete,
                      message: l10n.recordDeleteConfirm(category.name),
                      done: l10n.assetCategoryDeleted,
                      delete: (repository) =>
                          repository.deleteCategory(category.id),
                    ),
                  ),
              ],
            )
          : null,
    );
  }
}
