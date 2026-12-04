import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Receta de un kit: sus componentes y cuántas unidades lleva de cada uno.
/// Exige al menos un componente.
class KitLinesField extends StatelessWidget {
  const KitLinesField({
    required this.lines,
    required this.onChanged,
    super.key,
    this.excludedId,
  });

  final List<KitLine> lines;
  final ValueChanged<List<KitLine>> onChanged;

  /// El propio kit, que no puede ser componente suyo.
  final int? excludedId;

  Future<void> _add(BuildContext context) async {
    final product = await context.push<GenericProduct>(
      ProductPaths.pickComponent,
    );
    if (product == null) return;
    final repeated =
        product.id == excludedId ||
        lines.any((line) => line.componentId == product.id);
    if (repeated) return;
    onChanged([
      ...lines,
      KitLine(componentId: product.id, name: product.name, quantity: 1),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormField<void>(
      validator: (_) => lines.isEmpty ? l10n.kitNeedsComponents : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.productKitComponents, style: theme.textTheme.titleSmall),
          for (final line in lines)
            _KitLineRow(
              key: ValueKey(line.componentId),
              line: line,
              onQuantity: (value) => onChanged([
                for (final other in lines)
                  if (other.componentId == line.componentId)
                    other.withQuantity(value)
                  else
                    other,
              ]),
              onRemove: () => onChanged([
                for (final other in lines)
                  if (other.componentId != line.componentId) other,
              ]),
            ),
          OutlinedButton.icon(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.kitAddComponent),
          ),
          if (field.errorText != null)
            Text(
              field.errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}

class _KitLineRow extends StatelessWidget {
  const _KitLineRow({
    required this.line,
    required this.onQuantity,
    required this.onRemove,
    super.key,
  });

  final KitLine line;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(line.name)),
                IconButton(
                  tooltip: l10n.kitRemoveComponent(line.name),
                  icon: const Icon(Icons.close),
                  onPressed: onRemove,
                ),
              ],
            ),
            TextFormField(
              initialValue: '${line.quantity}',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l10n.kitQuantityPerKit),
              validator: (value) =>
                  requiredText(l10n)(value) ??
                  optionalInteger(l10n, min: 1)(value),
              onChanged: (value) => onQuantity(int.tryParse(value) ?? 0),
            ),
          ],
        ),
      ),
    );
  }
}
