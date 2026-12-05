import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/sites/site.dart';
import 'package:sga_bojanini/core/sites/site_providers.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/assets/application/asset_catalog_admin.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_drafts.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [placeId]) o editar un sitio dentro de la sede [siteId].
class AssetPlaceFormPage extends ConsumerWidget {
  const AssetPlaceFormPage({required this.siteId, super.key, this.placeId});

  final int siteId;
  final int? placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sites = ref.watch(allSiteListProvider);
    final place = sites.value
        ?.where((site) => site.id == siteId)
        .expand((site) => site.places)
        .where((place) => place.id == placeId)
        .firstOrNull;
    return FormPage(
      title: placeId == null ? l10n.assetPlaceAdd : l10n.assetPlaceEdit,
      sources: [sites],
      onRetry: () => ref.invalidate(allSiteListProvider),
      builder: (_) =>
          _PlaceForm(sites: sites.requireValue, siteId: siteId, place: place),
    );
  }
}

class _PlaceForm extends ConsumerStatefulWidget {
  const _PlaceForm({required this.sites, required this.siteId, this.place});

  final List<Site> sites;
  final int siteId;
  final SitePlace? place;

  @override
  ConsumerState<_PlaceForm> createState() => _PlaceFormState();
}

class _PlaceFormState extends ConsumerState<_PlaceForm> {
  late final _name = TextEditingController(text: widget.place?.name);
  late int _siteId = widget.siteId;
  late bool _active = widget.place?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.place?.id;
    final draft = PlaceDraft(
      siteId: _siteId,
      name: _name.text.trim(),
      isActive: _active,
    );
    final saved = await ref
        .read(assetCatalogActionsProvider.notifier)
        .write((repository) => repository.savePlace(draft, id: id));
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.assetPlaceCreated : l10n.assetPlaceUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(assetCatalogActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.place == null
          ? l10n.assetPlaceCreate
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        OptionDropdown<int>(
          label: l10n.assetPlaceSite,
          options: {for (final site in widget.sites) site.id: site.name},
          value: _siteId,
          onChanged: (value) => setState(() => _siteId = value ?? _siteId),
        ),
        TextFormField(
          controller: _name,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.assetPlaceActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
