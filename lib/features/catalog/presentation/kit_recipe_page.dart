import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/kit_lines_field.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Editar la receta completa de un kit.
class KitRecipePage extends ConsumerWidget {
  const KitRecipePage({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lines = ref.watch(kitLinesProvider(productId));
    return FormPage(
      title: l10n.kitRecipeTitle,
      sources: [lines],
      onRetry: () => ref.invalidate(kitLinesProvider(productId)),
      builder: (_) =>
          _RecipeForm(productId: productId, initial: lines.requireValue),
    );
  }
}

class _RecipeForm extends ConsumerStatefulWidget {
  const _RecipeForm({required this.productId, required this.initial});

  final int productId;
  final List<KitLine> initial;

  @override
  ConsumerState<_RecipeForm> createState() => _RecipeFormState();
}

class _RecipeFormState extends ConsumerState<_RecipeForm> {
  late List<KitLine> _lines = widget.initial;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(productActionsProvider.notifier)
        .syncKit(widget.productId, _lines);
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.kitRecipeSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WriteForm(
      submission: ref.watch(productActionsProvider),
      submitLabel: l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        KitLinesField(
          lines: _lines,
          excludedId: widget.productId,
          onChanged: (lines) => setState(() => _lines = lines),
        ),
      ],
    );
  }
}
