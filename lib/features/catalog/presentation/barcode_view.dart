import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_image.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Etiqueta en negro sobre blanco, para que cualquier lector la reconozca.
class BarcodeView extends StatelessWidget {
  const BarcodeView({
    required this.name,
    required this.code,
    required this.image,
    super.key,
  });

  static const _barsHeight = 96.0;

  final String name;
  final String code;
  final BarcodeImage? image;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const style = TextStyle(color: AppColors.black);
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          spacing: AppSpacing.sm,
          children: [
            if (image case final drawing?)
              Semantics(
                label: l10n.barcodeSemantics(code),
                image: true,
                child: SizedBox(
                  height: _barsHeight,
                  width: double.infinity,
                  child: CustomPaint(painter: _BarsPainter(drawing)),
                ),
              )
            else
              Text(l10n.barcodeUnavailable, style: style),
            Text(code, style: style),
            Text(name, style: style, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.image);

  final BarcodeImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / image.width;
    final paint = Paint()
      ..color = AppColors.black
      ..isAntiAlias = false;
    for (final bar in image.bars) {
      canvas.drawRect(
        Rect.fromLTWH(bar.x * scale, 0, bar.width * scale, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) => oldDelegate.image != image;
}
