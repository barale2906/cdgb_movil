import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';

class ZoneRepository {
  const ZoneRepository(this._dio);

  final Dio _dio;

  /// Zonas de los almacenes del usuario (el backend ya filtra).
  Future<List<Zone>> list() => apiCall(() async {
    final response = await _dio.get<dynamic>('/zones');
    return ApiResponse.list(response, Zone.fromJson);
  });
}

final zoneRepositoryProvider = Provider<ZoneRepository>(
  (ref) => ZoneRepository(ref.watch(dioProvider)),
);

final FutureProvider<List<Zone>> zonesProvider =
    FutureProvider.autoDispose<List<Zone>>(
      (ref) => ref.watch(zoneRepositoryProvider).list(),
    );
