import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_repository.dart';
import 'package:sga_bojanini/features/catalog/presentation/barcode_share_button.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Comparte el listado de productos activos con sus códigos.
class BarcodeListButton extends ConsumerWidget {
  const BarcodeListButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return BarcodeShareButton(
      fetch: () => ref.read(barcodeRepositoryProvider).list(),
      fileName: 'codigos-de-barras.html',
      builder: (onPressed) => IconButton(
        tooltip: l10n.barcodeShareList,
        icon: const Icon(Icons.qr_code_2),
        onPressed: onPressed,
      ),
    );
  }
}
