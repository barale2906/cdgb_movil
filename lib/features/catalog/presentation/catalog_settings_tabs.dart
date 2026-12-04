import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/searchable_list.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_record_tile.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/classification_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lista de una de las referencias, con el alta si hay permiso.
class _SettingsTab extends ConsumerWidget {
  const _SettingsTab({
    required this.kind,
    required this.newLabel,
    required this.list,
  });

  final CatalogKind kind;
  final String newLabel;
  final Widget list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canCreate = ref.watch(
      permissionServiceProvider.select((p) => p.can(catalogCreatePermission)),
    );
    return Scaffold(
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: kind,
              onPressed: () => unawaited(
                context.push(CatalogSettingsPaths.newRecord(kind)),
              ),
              icon: const Icon(Icons.add),
              label: Text(newLabel),
            )
          : null,
      body: list,
    );
  }
}

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsTab(
      kind: CatalogKind.categories,
      newLabel: l10n.categoryNew,
      list: SearchableList<ProductCategory>(
        provider: categorySearchProvider,
        searchHint: l10n.categorySearch,
        emptyMessage: l10n.categoryEmpty,
        bottomPadding: AppSpacing.fabClearance,
        itemBuilder: (_, category) => CatalogRecordTile(
          kind: CatalogKind.categories,
          id: category.id,
          title: category.name,
          subtitle: category.code,
          isActive: category.isActive,
          deleteTitle: l10n.categoryDelete,
          deleteMessage: l10n.categoryDeleteConfirm(category.name),
          deletedMessage: l10n.categoryDeleted,
        ),
      ),
    );
  }
}

class UnitsTab extends StatelessWidget {
  const UnitsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsTab(
      kind: CatalogKind.units,
      newLabel: l10n.unitNew,
      list: SearchableList<UnitOfMeasure>(
        provider: unitSearchProvider,
        searchHint: l10n.unitSearch,
        emptyMessage: l10n.unitEmpty,
        bottomPadding: AppSpacing.fabClearance,
        itemBuilder: (_, unit) => CatalogRecordTile(
          kind: CatalogKind.units,
          id: unit.id,
          title: unit.name,
          subtitle: unit.isBase
              ? '${unit.abbreviation} · ${l10n.unitIsBase}'
              : unit.abbreviation,
          isActive: unit.isActive,
          deleteTitle: l10n.unitDelete,
          deleteMessage: l10n.unitDeleteConfirm(unit.name),
          deletedMessage: l10n.unitDeleted,
        ),
      ),
    );
  }
}

class ClassificationsTab extends StatelessWidget {
  const ClassificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsTab(
      kind: CatalogKind.classifications,
      newLabel: l10n.classificationNew,
      list: SearchableList<ProductClassification>(
        provider: classificationSearchProvider,
        searchHint: l10n.classificationSearch,
        emptyMessage: l10n.classificationEmpty,
        bottomPadding: AppSpacing.fabClearance,
        itemBuilder: (_, classification) => CatalogRecordTile(
          kind: CatalogKind.classifications,
          id: classification.id,
          title: classification.name,
          subtitle: [
            classification.code,
            for (final flag in classification.flags)
              classificationFlagLabel(l10n, flag),
          ].join(' · '),
          deleteTitle: l10n.classificationDelete,
          deleteMessage: l10n.classificationDeleteConfirm(classification.name),
          deletedMessage: l10n.classificationDeleted,
        ),
      ),
    );
  }
}

class PresentationsTab extends StatelessWidget {
  const PresentationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsTab(
      kind: CatalogKind.presentations,
      newLabel: l10n.presentationNew,
      list: SearchableList<ProductPresentation>(
        provider: presentationSearchProvider,
        searchHint: l10n.presentationSearch,
        emptyMessage: l10n.presentationEmpty,
        bottomPadding: AppSpacing.fabClearance,
        itemBuilder: (_, presentation) => CatalogRecordTile(
          kind: CatalogKind.presentations,
          id: presentation.id,
          title: presentation.name,
          subtitle: [
            ?presentation.code,
            l10n.presentationFactorValue(
              AppFormat.decimal(presentation.factorToBase ?? 0),
            ),
          ].join(' · '),
          isActive: presentation.isActive,
          deleteTitle: l10n.presentationDelete,
          deleteMessage: l10n.presentationDeleteConfirm(presentation.name),
          deletedMessage: l10n.presentationDeleted,
        ),
      ),
    );
  }
}
