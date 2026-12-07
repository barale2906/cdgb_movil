import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/idempotency.dart';
import 'package:sga_bojanini/core/purchasing/order_reception.dart';
import 'package:sga_bojanini/core/purchasing/order_reception_repository.dart';
import 'package:sga_bojanini/core/signing/pending_signatures.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/inventory/application/inventory_providers.dart';
import 'package:sga_bojanini/features/inventory/application/pending_providers.dart';
import 'package:sga_bojanini/features/inventory/data/inventory_repository.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/features/inventory/data/movement_requests.dart';

/// Entrada registrada para una orden de compra.
class OrderEntryResult {
  const OrderEntryResult(this.document, {this.orderError});

  final MovementDocument document;

  /// Por qué no se actualizó la orden; `null` si quedó actualizada.
  final ApiException? orderError;
}

/// Registra movimientos. Un solo envío en vuelo y nunca reintenta solo; cada
/// envío lleva una clave de idempotencia para no duplicar el comprobante si el
/// usuario lo repite. Al terminar, refresca stock, lotes y comprobantes.
class MovementController extends SubmissionNotifier {
  InventoryRepository get _repository => ref.read(inventoryRepositoryProvider);

  final _keys = IdempotencyKeyHolder();

  Future<MovementDocument?> entry(EntryRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerEntry(request, idempotencyKey: key),
  );

  /// Entrada de una orden de compra: carga el stock y luego anota lo recibido
  /// en la orden. Si esto último falla, la entrada ya quedó registrada y el
  /// error viaja en el resultado.
  Future<OrderEntryResult?> entryForOrder(
    EntryRequest request, {
    required int orderId,
    required List<PurchaseReceiveLine> lines,
  }) async {
    // Se leen antes de esperar: salir de la pantalla no debe dejar la orden
    // sin actualizar.
    final orders = ref.read(orderReceptionRepositoryProvider);
    final revision = ref.read(purchaseOrdersRevisionProvider.notifier);
    final repository = _repository;
    return _send(request.toJson(), (key) async {
      final document = await repository.registerEntry(
        request,
        idempotencyKey: key,
      );
      try {
        await orders.receive(orderId, lines);
        return OrderEntryResult(document);
      } on ApiException catch (error) {
        return OrderEntryResult(document, orderError: error);
      } finally {
        revision.bump();
      }
    });
  }

  Future<MovementDocument?> exit(ExitRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerExit(request, idempotencyKey: key),
  );

  Future<MovementDocument?> transfer(TransferRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerTransfer(request, idempotencyKey: key),
  );

  Future<MovementLine?> adjustment(AdjustmentRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerAdjustment(request, idempotencyKey: key),
  );

  Future<MovementLine?> returnStock(ReturnRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerReturn(request, idempotencyKey: key),
  );

  Future<MovementLine?> writeOff(WriteOffRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerWriteOff(request, idempotencyKey: key),
  );

  Future<MovementLine?> loss(LossRequest request) => _send(
    request.toJson(),
    (key) => _repository.registerLoss(request, idempotencyKey: key),
  );

  /// Envía con una clave de idempotencia estable mientras el contenido no
  /// cambie; tras un tiempo de espera agotado se conserva para el reenvío.
  Future<T?> _send<T extends Object>(
    Map<String, dynamic> body,
    Future<T> Function(String key) call,
  ) async {
    final key = _keys.keyFor(body);
    final result = await runValue(() => call(key));
    _keys.settle(succeeded: result != null, error: state.error);
    if (result != null) _refreshLists();
    return result;
  }

  void _refreshLists() {
    ref
      ..invalidate(stockListProvider)
      ..invalidate(lowStockProvider)
      ..invalidate(batchListProvider)
      ..invalidate(expiringBatchesProvider)
      ..invalidate(expiredBatchesProvider)
      ..invalidate(documentListProvider)
      ..invalidate(pendingSummaryProvider)
      ..invalidate(pendingListProvider)
      ..invalidate(movementListProvider);
  }
}

final NotifierProvider<MovementController, SubmissionState>
movementControllerProvider =
    NotifierProvider.autoDispose<MovementController, SubmissionState>(
      MovementController.new,
    );
