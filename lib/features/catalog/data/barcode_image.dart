import 'package:flutter/foundation.dart';

/// Una barra negra: posición y ancho en las unidades del dibujo.
typedef Bar = ({double x, double width});

/// Código de barras tal como lo dibuja el servidor (SVG de rectángulos).
@immutable
class BarcodeImage {
  const BarcodeImage({required this.width, required this.bars});

  final double width;
  final List<Bar> bars;

  /// `null` si el dibujo no tiene el formato esperado.
  static BarcodeImage? parse(String svg) {
    final width = double.tryParse(_size.firstMatch(svg)?.group(1) ?? '');
    final bars = [
      for (final match in _bar.allMatches(svg))
        (
          x: double.parse(match.group(1)!),
          width: double.parse(match.group(2)!),
        ),
    ];
    if (width == null || width <= 0 || bars.isEmpty) return null;
    return BarcodeImage(width: width, bars: bars);
  }

  static final _size = RegExp(r'<svg\s[^>]*?width="([\d.]+)"');
  static final _bar = RegExp(r'<rect\s+x="([\d.]+)"[^>]*?\swidth="([\d.]+)"');
}
