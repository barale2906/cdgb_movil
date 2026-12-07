import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/choice_filter_bar.dart';
import 'package:sga_bojanini/core/widgets/paged_list_view.dart';
import 'package:sga_bojanini/core/widgets/search_field.dart';
import 'package:sga_bojanini/core/widgets/share_download_button.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_export_repository.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_repository.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_catalog_paths.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_list_filters.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Filtros de la lista: por estado o "vencidos".
enum _Filter { scheduled, overdue, inProgress, completed, cancelled, all }

/// Mantenimientos de activos: programados, vencidos, en curso y realizados.
class MaintenancePage extends ConsumerStatefulWidget {
  const MaintenancePage({super.key});

  @override
  ConsumerState<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends ConsumerState<MaintenancePage> {
  _Filter _filter = _Filter.scheduled;
  String _search = '';
  MaintenanceExtraFilters _extra = const MaintenanceExtraFilters();
  DateTime? _month;

  MaintenanceQuery get _query => MaintenanceQuery(
    search: _search,
    type: _extra.type,
    assetType: _extra.assetType,
    siteId: _extra.siteId,
    month: _month,
    overdue: _filter == _Filter.overdue,
    status: switch (_filter) {
      _Filter.scheduled => MaintenanceStatus.scheduled,
      _Filter.inProgress => MaintenanceStatus.inProgress,
      _Filter.completed => MaintenanceStatus.completed,
      _Filter.cancelled => MaintenanceStatus.cancelled,
      _Filter.overdue || _Filter.all => null,
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = maintenanceListProvider(_query);
    final notifier = ref.read(provider.notifier);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: SearchField(
                  hint: l10n.assetSearchHint,
                  onChanged: (value) => setState(() => _search = value),
                ),
              ),
              MaintenanceFiltersButton(
                filters: _extra,
                onChanged: (value) => setState(() => _extra = value),
              ),
              if (ref
                  .watch(permissionServiceProvider)
                  .can(assetExportPermission))
                _ScheduleExport(query: _query),
            ],
          ),
        ),
        ChoiceFilterBar<_Filter>(
          options: {
            _Filter.scheduled: l10n.maintenanceStatusScheduled,
            _Filter.overdue: l10n.maintenanceStatusOverdue,
            _Filter.inProgress: l10n.maintenanceStatusInProgress,
            _Filter.completed: l10n.maintenanceStatusCompleted,
            _Filter.cancelled: l10n.maintenanceStatusCancelled,
            _Filter.all: l10n.filterAll,
          },
          selected: _filter,
          onSelected: (value) => setState(() => _filter = value),
        ),
        MaintenanceMonthSelector(
          month: _month,
          onChanged: (value) => setState(() => _month = value),
        ),
        Expanded(
          child: PagedListView<AssetMaintenance>(
            state: ref.watch(provider),
            onRefresh: notifier.refresh,
            onLoadMore: notifier.loadMore,
            onRetry: notifier.retry,
            emptyMessage: l10n.maintenanceEmpty,
            emptyIcon: Icons.build_outlined,
            itemBuilder: (context, item) => MaintenanceTile(item),
          ),
        ),
      ],
    );
  }
}

class _ScheduleExport extends ConsumerWidget {
  const _ScheduleExport({required this.query});

  final MaintenanceQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ShareDownloadButton(
      fetch: () =>
          ref.read(assetExportRepositoryProvider).maintenanceSchedule(query),
      fileName: 'cronograma-mantenimiento.xlsx',
      builder: (onShare) => IconButton(
        tooltip: AppLocalizations.of(context).maintenanceExport,
        icon: const Icon(Icons.download_outlined),
        onPressed: onShare,
      ),
    );
  }
}
