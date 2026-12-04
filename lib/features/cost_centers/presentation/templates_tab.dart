import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/clinical/clinical_template.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_write.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Plantillas de evolución clínica por servicio o procedimiento.
class TemplatesTab extends ConsumerWidget {
  const TemplatesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final templates = ref.watch(templateListProvider);
    // Para crear hay que elegir el servicio del árbol.
    final canCreate = permissions.canAll(const [
      templateCreatePermission,
      serviceViewPermission,
    ]);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () =>
                  unawaited(context.push(CostCenterPaths.newTemplate)),
              icon: const Icon(Icons.add),
              label: Text(l10n.templateNew),
            )
          : null,
      body: templates.when(
        skipLoadingOnReload: true,
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(templateListProvider),
        ),
        data: (items) => items.isEmpty
            ? EmptyState(
                icon: Icons.description_outlined,
                message: l10n.templatesEmpty,
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(templateListProvider.future),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSizes.minTouchTarget + AppSpacing.xl,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) =>
                      _TemplateCard(template: items[index]),
                ),
              ),
      ),
    );
  }
}

class _TemplateCard extends ConsumerWidget {
  const _TemplateCard({required this.template});

  final ClinicalTemplate template;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final title = template.title ?? l10n.templateUntitled;
    final canEdit = permissions.can(templateEditPermission);
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (template.medicalServiceName case final service?) Text(service),
            if (!template.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.info),
          ],
        ),
        onTap: canEdit
            ? () => unawaited(
                context.push(CostCenterPaths.editTemplate(template.id)),
              )
            : null,
        trailing: ActionMenu(
          tooltip: l10n.recordOptions(title),
          enabled: !ref.watch(costCenterActionsProvider).isSubmitting,
          actions: [
            if (canEdit)
              (
                label: l10n.recordEdit,
                run: () =>
                    context.push(CostCenterPaths.editTemplate(template.id)),
              ),
            if (permissions.can(templateDeletePermission))
              (
                label: l10n.recordDelete,
                run: () => confirmCostCenterDelete(
                  context,
                  ref,
                  title: l10n.templateDelete,
                  message: l10n.costCenterDeleteConfirm(title),
                  done: l10n.templateDeleted,
                  delete: (repository) =>
                      repository.deleteTemplate(template.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
