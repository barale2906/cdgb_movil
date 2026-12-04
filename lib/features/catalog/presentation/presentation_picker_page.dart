import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/searchable_list.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Elegir una presentación para asignarla a un producto: devuelve la tocada.
/// Las que ya tiene se ven, pero no se pueden elegir.
class PresentationPickerPage extends StatelessWidget {
  const PresentationPickerPage({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.productChoosePresentation)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: SearchableList<ProductPresentation>(
                provider: presentationSearchProvider,
                searchHint: l10n.presentationSearch,
                emptyMessage: l10n.presentationEmpty,
                itemBuilder: (_, item) =>
                    _Choice(productId: productId, presentation: item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends ConsumerWidget {
  const _Choice({required this.productId, required this.presentation});

  final int productId;
  final ProductPresentation presentation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final assigned = ref.watch(presentationsProvider(productId)).value;
    final taken = assigned?.any((p) => p.id == presentation.id) ?? true;
    final unavailable = !presentation.isActive || taken;
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        enabled: !unavailable,
        title: Text(presentation.name),
        subtitle: Text(
          [
            l10n.presentationFactorValue(
              AppFormat.decimal(presentation.factorToBase ?? 0),
            ),
            if (!presentation.isActive) l10n.statusInactive,
            if (assigned != null && taken) l10n.presentationAlreadyAssigned,
          ].join(' · '),
        ),
        onTap: () => context.pop(presentation),
      ),
    );
  }
}
