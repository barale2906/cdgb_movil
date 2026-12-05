import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/core/network/idempotency.dart';
import 'package:sga_bojanini/core/signing/signoff.dart';
import 'package:sga_bojanini/features/inventory/data/batch.dart';
import 'package:sga_bojanini/features/inventory/data/inventory_queries.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/features/inventory/data/movement_requests.dart';
import 'package:sga_bojanini/features/inventory/data/receiver_option.dart';
import 'package:sga_bojanini/features/inventory/data/stock_item.dart';

/// Stock, lotes, movimientos y comprobantes
/// (`docs/app-movil/05-inventory.md` del backend).
class InventoryRepository {
  const InventoryRepository(this._dio);

  final Dio _dio;

  // ---- Stock ----

  Future<PagedList<StockItem>> stock({
    required int warehouseId,
    int page = 1,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/stock',
      queryParameters: {
        'warehouse_id': warehouseId,
        'page': page,
        'per_page': ApiResponse.defaultPageSize,
      },
    );
    return ApiResponse.page(response, StockItem.fromJson);
  });

  /// Productos por debajo del punto de reorden (sin paginar).
  Future<List<StockItem>> lowStock({required int warehouseId}) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(
          '/stock/low',
          queryParameters: {'warehouse_id': warehouseId},
        );
        return ApiResponse.list(response, StockItem.fromJson);
      });

  // ---- Lotes ----

  Future<PagedList<Batch>> batches(BatchQuery query, {int page = 1}) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(
          '/batches',
          queryParameters: {
            'warehouse_id': ?query.warehouseId,
            'status': ?query.status?.name,
            'page': page,
            'per_page': ApiResponse.defaultPageSize,
          },
        );
        return ApiResponse.page(response, Batch.fromJson);
      });

  Future<List<Batch>> expiringBatches({int days = 30}) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/batches/expiring',
      queryParameters: {'days': days},
    );
    return ApiResponse.list(response, Batch.fromJson);
  });

  Future<List<Batch>> expiredBatches() => apiCall(() async {
    final response = await _dio.get<dynamic>('/batches/expired');
    return ApiResponse.list(response, Batch.fromJson);
  });

  Future<Batch> batch(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>('/batches/$id');
    return Batch.fromJson(ApiResponse.object(response));
  });

  /// Lotes de un producto; con [availableForExit] solo los que se pueden
  /// despachar (no vencidos y con saldo).
  Future<List<Batch>> productBatches(
    int genericProductId, {
    int? warehouseId,
    bool availableForExit = false,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/generic-products/$genericProductId/batches',
      queryParameters: {
        'warehouse_id': ?warehouseId,
        if (availableForExit) 'available_for_exit': true,
      },
    );
    return ApiResponse.list(response, Batch.fromJson);
  });

  // ---- Datos de apoyo para los formularios ----

  /// Centros de costo activos (`centros_costo.ver`).
  Future<List<CostCenterRef>> costCenters() => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/cost-centers',
      queryParameters: {'is_active': true},
    );
    return ApiResponse.list(response, CostCenterRef.fromJson);
  });

  // ---- Comprobantes y movimientos ----

  Future<PagedList<MovementDocument>> documents(
    DocumentQuery query, {
    int page = 1,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movement-documents',
      queryParameters: {
        'warehouse_id': ?query.warehouseId,
        if (query.status case final status?)
          'status': const DocumentStatusConverter().toJson(status),
        'page': page,
        'per_page': ApiResponse.defaultPageSize,
      },
    );
    return ApiResponse.page(response, MovementDocument.fromJson);
  });

  Future<MovementDocument> document(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>('/movement-documents/$id');
    return MovementDocument.fromJson(ApiResponse.object(response));
  });

  Future<PagedList<MovementLine>> movements({
    required int warehouseId,
    int page = 1,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movements',
      queryParameters: {
        'warehouse_id': warehouseId,
        'page': page,
        'per_page': ApiResponse.defaultPageSize,
      },
    );
    return ApiResponse.page(response, MovementLine.fromJson);
  });

  // ---- Registro de operaciones: nunca se reintentan solas; la clave de
  // idempotencia evita duplicados si el usuario repite el envío ----

  Future<MovementDocument> registerEntry(
    EntryRequest request, {
    String? idempotencyKey,
  }) => _postDocument(
    '/movements/entry',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementDocument> registerExit(
    ExitRequest request, {
    String? idempotencyKey,
  }) => _postDocument(
    '/movements/exit',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementDocument> registerTransfer(
    TransferRequest request, {
    String? idempotencyKey,
  }) => _postDocument(
    '/movements/transfer',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementLine> registerAdjustment(
    AdjustmentRequest request, {
    String? idempotencyKey,
  }) => _postLine(
    '/movements/adjustment',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementLine> registerReturn(
    ReturnRequest request, {
    String? idempotencyKey,
  }) => _postLine(
    '/movements/return',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementLine> registerWriteOff(
    WriteOffRequest request, {
    String? idempotencyKey,
  }) => _postLine(
    '/movements/write-off',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementLine> registerLoss(
    LossRequest request, {
    String? idempotencyKey,
  }) => _postLine(
    '/movements/loss',
    request.toJson(),
    idempotencyKey,
  );

  Future<MovementDocument> confirm(int documentId, ConfirmRequest request) =>
      apiCall(() async {
        final response = await _dio.post<dynamic>(
          '/movement-documents/$documentId/confirm',
          data: request.toJson(),
        );
        return MovementDocument.fromJson(ApiResponse.object(response));
      });

  /// Anula un pendiente: se conserva el registro y se libera lo apartado.
  Future<void> cancel(int documentId, String reason) => apiCall(
    () => _dio.post<dynamic>(
      '/movement-documents/$documentId/cancel',
      data: {'reason': reason},
    ),
  );

  // ---- Pendientes de firma ----

  /// Pendientes de los almacenes del usuario, del más antiguo al más nuevo.
  /// [level] es `warning` u `overdue`.
  Future<PagedList<MovementDocument>> pendingSignatures({
    String? level,
    int page = 1,
  }) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movement-documents/pending-signatures',
      queryParameters: {
        'level': ?level,
        'page': page,
        'per_page': ApiResponse.defaultPageSize,
      },
    );
    return ApiResponse.page(response, MovementDocument.fromJson);
  });

  /// Comprobantes que esperan la firma de recepción del usuario.
  Future<List<MovementDocument>> assignedToMe() => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movement-documents/assigned-to-me',
      queryParameters: {'per_page': ApiResponse.maxPageSize},
    );
    return ApiResponse.list(response, MovementDocument.fromJson);
  });

  /// Detalle para quien recibe, aunque no consulte el inventario.
  Future<MovementDocument> receptionDocument(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movement-documents/$id/reception',
    );
    return MovementDocument.fromJson(ApiResponse.object(response));
  });

  Future<List<ReceiverOption>> receivers(String search) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/movement-documents/receivers',
      queryParameters: {if (search.isNotEmpty) 'search': search},
    );
    return ApiResponse.list(response, ReceiverOption.fromJson);
  });

  /// Firma la entrega y deja la recepción asignada a [receiverId].
  Future<void> signDelivery(
    int documentId, {
    required int receiverId,
    ExternalSigner? deliveredBy,
  }) => apiCall(
    () => _dio.post<dynamic>(
      '/movement-documents/$documentId/sign-delivery',
      data: {
        'receiver_user_id': receiverId,
        if (deliveredBy != null) 'delivered_by': deliveredBy.toJson(),
      },
    ),
  );

  /// Firma de recepción del usuario asignado; confirma el comprobante.
  Future<void> signReception(int documentId, {ExternalSigner? receivedBy}) =>
      apiCall(
        () => _dio.post<dynamic>(
          '/movement-documents/$documentId/sign-reception',
          data: {if (receivedBy != null) 'received_by': receivedBy.toJson()},
        ),
      );

  Future<void> sendEmail(int documentId, List<String> recipients) => apiCall(
    () => _dio.post<dynamic>(
      '/movement-documents/$documentId/send-email',
      data: {'recipients': recipients},
    ),
  );

  /// PDF del comprobante (binario; el enlace directo respondería 401).
  Future<Uint8List> pdf(int documentId) => apiCall(() async {
    final response = await _dio.get<List<int>>(
      '/movement-documents/$documentId/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  });

  /// Imagen (data URL) de la firma de un rol: `delivered_by` | `received_by`.
  Future<String?> signatureImage(int documentId, String role) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(
          '/movement-documents/$documentId/signature/$role',
        );
        return ApiResponse.object(response)['signature_data'] as String?;
      });

  Future<MovementDocument> _postDocument(
    String path,
    Json body,
    String? idempotencyKey,
  ) => apiCall(() async {
    final response = await _dio.post<dynamic>(
      path,
      data: body,
      options: Options(headers: IdempotencyKey.headers(idempotencyKey)),
    );
    return MovementDocument.fromJson(ApiResponse.object(response));
  });

  Future<MovementLine> _postLine(
    String path,
    Json body,
    String? idempotencyKey,
  ) => apiCall(() async {
    final response = await _dio.post<dynamic>(
      path,
      data: body,
      options: Options(headers: IdempotencyKey.headers(idempotencyKey)),
    );
    return MovementLine.fromJson(ApiResponse.object(response));
  });
}

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepository(ref.watch(dioProvider)),
);
