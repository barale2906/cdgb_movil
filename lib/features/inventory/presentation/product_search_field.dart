import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/catalog/product_repository.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/debouncer.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/inline_error.dart';
import 'package:sga_bojanini/features/inventory/presentation/scan_page.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const _barcodePermission = 'generic-products.barcode';
const _maxSuggestions = 8;
const _searchDelay = Duration(milliseconds: 350);

/// Campo de producto con búsqueda integrada: al escribir (o escanear el código
/// de barras) muestra las coincidencias debajo y, al elegir una, entrega el
/// producto con su detalle (variantes y unidad base). Con un producto elegido
/// muestra su nombre y permite borrarlo para buscar otro.
class ProductSearchField extends ConsumerStatefulWidget {
  const ProductSearchField({
    required this.product,
    required this.onPicked,
    required this.onCleared,
    super.key,
    this.errorText,
    this.autofocus = false,
  });

  final GenericProduct? product;
  final ValueChanged<GenericProduct> onPicked;
  final VoidCallback onCleared;
  final String? errorText;

  /// Toma el foco al mostrarse (después de agregar una línea, para seguir con
  /// el siguiente producto).
  final bool autofocus;

  @override
  ConsumerState<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends ConsumerState<ProductSearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _debouncer = Debouncer(_searchDelay);
  String _query = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.product?.name ?? '';
    if (widget.autofocus) {
      // `autofocus` no basta: el panel recuerda el último campo enfocado
      // (p. ej. «Motivo») y recupera ese foco al destruirse el anterior.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(ProductSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.product?.id == oldWidget.product?.id) return;
    _controller.text = widget.product?.name ?? '';
    _query = '';
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debouncer.run(() {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  void _clear() {
    _debouncer.dispose();
    _controller.clear();
    setState(() => _query = '');
    if (widget.product != null) widget.onCleared();
  }

  void _showError(ApiException error) {
    final l10n = AppLocalizations.of(context);
    AppSnackbar.show(
      context,
      error.message.isEmpty ? l10n.errorGeneric : error.message,
      kind: AppSnackbarKind.error,
      closeLabel: l10n.actionClose,
    );
  }

  Future<void> _choose(GenericProduct summary) async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      final detail = await ref.read(productDetailProvider(summary.id).future);
      if (mounted) widget.onPicked(detail);
    } on ApiException catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _scan() async {
    final l10n = AppLocalizations.of(context);
    final code = await context.push<String>(ScanPage.path);
    if (code == null || !mounted) return;
    try {
      final found = await ref.read(productRepositoryProvider).byBarcode(code);
      await _choose(found);
    } on NotFoundException {
      if (mounted) {
        AppSnackbar.show(
          context,
          l10n.scanNotFound(code),
          kind: AppSnackbarKind.warning,
        );
      }
    } on ApiException catch (error) {
      if (mounted) _showError(error);
    }
  }

  Widget _suffix(AppLocalizations l10n, {required bool canScan}) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: SizedBox.square(
          dimension: AppSizes.iconCompact,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    const target = BoxConstraints(
      minWidth: AppSizes.minTouchTarget,
      minHeight: AppSizes.minTouchTarget,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_controller.text.isNotEmpty)
          IconButton(
            tooltip: l10n.searchClear,
            constraints: target,
            icon: const Icon(Icons.close),
            onPressed: _clear,
          ),
        if (canScan && widget.product == null)
          IconButton(
            tooltip: l10n.scanAction,
            constraints: target,
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => unawaited(_scan()),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canScan = ref
        .watch(permissionServiceProvider)
        .can(_barcodePermission);
    final product = widget.product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          readOnly: product != null,
          maxLines: product == null ? 1 : null,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          decoration: InputDecoration(
            labelText: l10n.fieldProduct,
            hintText: l10n.catalogSearchProducts,
            errorText: widget.errorText,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _suffix(l10n, canScan: canScan),
          ),
        ),
        if (product == null && _query.isNotEmpty)
          _Suggestions(query: _query, onPicked: _choose),
      ],
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.query, required this.onPicked});

  final String query;
  final ValueChanged<GenericProduct> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(productSearchProvider(query));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: result.when(
        skipLoadingOnReload: true,
        loading: () => const LinearProgressIndicator(),
        error: (error, _) => InlineError(
          error: error,
          onRetry: () => ref.invalidate(productSearchProvider(query)),
        ),
        data: (products) => products.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(l10n.noProductsFound),
              )
            : Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final product in products.take(_maxSuggestions))
                      ListTile(
                        minTileHeight: AppSizes.minTouchTarget,
                        title: Text(product.name),
                        subtitle: product.barcode == null
                            ? null
                            : Text(product.barcode!),
                        onTap: () => onPicked(product),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
