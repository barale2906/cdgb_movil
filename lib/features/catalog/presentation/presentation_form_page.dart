import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/presentation/presentation_form.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [presentationId]) o editar una presentación.
class PresentationFormPage extends ConsumerWidget {
  const PresentationFormPage({super.key, this.presentationId});

  final int? presentationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(allPresentationsProvider);
    final units = ref.watch(unitSearchProvider(''));
    return FormPage(
      title: presentationId == null
          ? l10n.presentationNew
          : l10n.presentationEditTitle,
      sources: [all, units],
      onRetry: () => ref
        ..invalidate(allPresentationsProvider)
        ..invalidate(unitSearchProvider),
      builder: (_) => PresentationForm(
        presentation: all.requireValue
            .where((p) => p.id == presentationId)
            .firstOrNull,
        all: all.requireValue,
        units: units.requireValue,
      ),
    );
  }
}
