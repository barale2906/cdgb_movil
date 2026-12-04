import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_centers_providers.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/service_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Servicios médicos con sus procedimientos. Quien edita puede ver también los
/// inactivos y administrarlos.
class ServicesTab extends ConsumerStatefulWidget {
  const ServicesTab({super.key});

  @override
  ConsumerState<ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends ConsumerState<ServicesTab> {
  bool _showInactive = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final provider = _showInactive
        ? fullServiceTreeProvider
        : serviceTreeProvider;
    final tree = ref.watch(provider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: permissions.can(serviceCreatePermission)
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () =>
                  unawaited(context.push(CostCenterPaths.newService)),
              icon: const Icon(Icons.add),
              label: Text(l10n.serviceNew),
            )
          : null,
      body: Column(
        children: [
          if (permissions.can(serviceEditPermission))
            SwitchListTile(
              title: Text(l10n.catalogShowInactive),
              value: _showInactive,
              onChanged: (value) => setState(() => _showInactive = value),
            ),
          Expanded(
            child: tree.when(
              skipLoadingOnReload: true,
              loading: () => const SkeletonList(),
              error: (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (services) => services.isEmpty
                  ? EmptyState(
                      icon: Icons.medical_services_outlined,
                      message: l10n.servicesEmpty,
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(provider.future),
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          // Que el botón flotante no tape el último.
                          AppSizes.minTouchTarget + AppSpacing.xl,
                        ),
                        itemCount: services.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) =>
                            ServiceTile(service: services[index]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
