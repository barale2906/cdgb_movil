import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_image.dart';

/// Etiquetas de código de barras (`generic-products.barcode`).
class BarcodeRepository {
  const BarcodeRepository(this._dio);

  static const _products = '/generic-products';

  final Dio _dio;

  /// Barras del producto; `null` si no se pueden dibujar.
  Future<BarcodeImage?> image(int productId) async => BarcodeImage.parse(
    utf8.decode(await _download('$_products/$productId/barcode')),
  );

  /// Etiqueta de un producto, como página lista para imprimir.
  Future<Uint8List> label(int productId) =>
      _download('$_products/$productId/barcode/print');

  /// Listado de los productos activos con sus códigos, listo para imprimir.
  Future<Uint8List> list() => _download('$_products/barcodes/list');

  Future<Uint8List> _download(String path) => apiCall(() async {
    final response = await _dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  });
}

final barcodeRepositoryProvider = Provider<BarcodeRepository>(
  (ref) => BarcodeRepository(ref.watch(dioProvider)),
);
