import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/assets/application/asset_catalog_admin.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_drafts.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalogs.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [siteId]) o editar una sede.
class AssetSiteFormPage extends ConsumerWidget {
  const AssetSiteFormPage({super.key, this.siteId});

  final int? siteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = siteId;
    final current = id == null
        ? null
        : ref
              .watch(allSiteListProvider)
              .whenData((all) => all.where((s) => s.id == id).firstOrNull);
    return FormPage(
      title: id == null ? l10n.assetSiteNew : l10n.assetSiteEdit,
      sources: [?current],
      onRetry: () => ref.invalidate(allSiteListProvider),
      builder: (_) => _SiteForm(site: current?.value),
    );
  }
}

class _SiteForm extends ConsumerStatefulWidget {
  const _SiteForm({this.site});

  final AssetSite? site;

  @override
  ConsumerState<_SiteForm> createState() => _SiteFormState();
}

class _SiteFormState extends ConsumerState<_SiteForm> {
  late final _name = TextEditingController(text: widget.site?.name);
  late final _address = TextEditingController(text: widget.site?.address);
  late bool _active = widget.site?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.site?.id;
    final draft = SiteDraft(
      name: _name.text.trim(),
      address: blankToNull(_address.text),
      isActive: _active,
    );
    final saved = await ref
        .read(assetCatalogActionsProvider.notifier)
        .write((repository) => repository.saveSite(draft, id: id));
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.assetSiteCreated : l10n.assetSiteUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(assetCatalogActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.site == null ? l10n.assetSiteCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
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
        LabeledTextField(
          label: l10n.assetSiteAddress,
          controller: _address,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.assetSiteActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
