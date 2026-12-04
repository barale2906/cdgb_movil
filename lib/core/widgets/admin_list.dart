import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/searchable_list.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lista administrable: búsqueda, filtro para incluir los inactivos y botón
/// de alta.
class AdminList<T> extends StatefulWidget {
  const AdminList({
    required this.activeProvider,
    required this.allProvider,
    required this.searchHint,
    required this.emptyMessage,
    required this.canShowInactive,
    required this.newLabel,
    required this.titleOf,
    required this.isActive,
    super.key,
    this.onTap,
    this.trailingOf,
    this.onNew,
    this.subtitleOf,
    this.badgesOf,
  });

  final FutureProviderFamily<List<T>, String> activeProvider;
  final FutureProviderFamily<List<T>, String> allProvider;
  final String searchHint;
  final String emptyMessage;
  final bool canShowInactive;
  final String newLabel;

  /// `null` si el usuario no puede crear.
  final VoidCallback? onNew;
  final String Function(T) titleOf;
  final String? Function(T)? subtitleOf;
  final Widget Function(T)? badgesOf;
  final bool Function(T) isActive;

  /// `null` si tocar un elemento no hace nada.
  final ValueChanged<T>? onTap;

  /// Control al final de cada fila; sin él, una flecha cuando se puede tocar.
  final Widget? Function(T)? trailingOf;

  @override
  State<AdminList<T>> createState() => _AdminListState<T>();
}

class _AdminListState<T> extends State<AdminList<T>> {
  bool _withInactive = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onNew = widget.onNew;
    return Scaffold(
      floatingActionButton: onNew == null
          ? null
          : FloatingActionButton.extended(
              heroTag: widget.newLabel,
              onPressed: onNew,
              icon: const Icon(Icons.add),
              label: Text(widget.newLabel),
            ),
      body: Column(
        children: [
          if (widget.canShowInactive)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: FilterChip(
                  label: Text(l10n.catalogShowInactive),
                  selected: _withInactive,
                  onSelected: (value) => setState(() => _withInactive = value),
                ),
              ),
            ),
          Expanded(
            child: SearchableList<T>(
              provider: _withInactive
                  ? widget.allProvider
                  : widget.activeProvider,
              searchHint: widget.searchHint,
              emptyMessage: widget.emptyMessage,
              bottomPadding: onNew == null
                  ? AppSpacing.md
                  : AppSpacing.fabClearance,
              itemBuilder: (_, item) => _tile(l10n, item),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(AppLocalizations l10n, T item) {
    final subtitle = widget.subtitleOf?.call(item);
    final badges = widget.badgesOf?.call(item);
    final active = widget.isActive(item);
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(widget.titleOf(item)),
        subtitle: subtitle == null && badges == null && active
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle != null) Text(subtitle),
                  ?badges,
                  if (!active)
                    StatusChip(
                      label: l10n.statusInactive,
                      kind: StatusKind.error,
                    ),
                ],
              ),
        trailing: widget.trailingOf != null
            ? widget.trailingOf!(item)
            : widget.onTap == null
            ? null
            : const Icon(Icons.chevron_right),
        onTap: widget.onTap == null ? null : () => widget.onTap!(item),
      ),
    );
  }
}
