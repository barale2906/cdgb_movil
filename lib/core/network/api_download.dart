import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';

/// Descarga un archivo (PDF, Excel…) con la sesión actual.
Future<Uint8List> apiDownload(
  Dio dio,
  String path, {
  Map<String, Object?>? queryParameters,
}) => apiCall(() async {
  final response = await dio.get<List<int>>(
    path,
    queryParameters: queryParameters,
    options: Options(responseType: ResponseType.bytes),
  );
  return Uint8List.fromList(response.data ?? const []);
});
