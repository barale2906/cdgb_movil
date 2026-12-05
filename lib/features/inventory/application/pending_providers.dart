import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show FutureProviderFamily, NotifierProviderFamily;
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/paging/paged_notifier.dart';
import 'package:sga_bojanini/features/inventory/data/inventory_repository.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/features/inventory/data/receiver_option.dart';

/// Antigüedad por la que se filtran los pendientes.
enum PendingLevel { all, warning, overdue }

class PendingListNotifier extends PagedNotifier<MovementDocument> {
  PendingListNotifier(this.level);

  final PendingLevel level;

  @override
  Future<PagedList<MovementDocument>> fetchPage(int page) => ref
      .read(inventoryRepositoryProvider)
      .pendingSignatures(
        level: level == PendingLevel.all ? null : level.name,
        page: page,
      );
}

final NotifierProviderFamily<
  PendingListNotifier,
  PagedState<MovementDocument>,
  PendingLevel
>
pendingListProvider = NotifierProvider.autoDispose
    .family<PendingListNotifier, PagedState<MovementDocument>, PendingLevel>(
      PendingListNotifier.new,
    );

final FutureProvider<List<MovementDocument>> assignedToMeProvider =
    FutureProvider.autoDispose<List<MovementDocument>>(
      (ref) => ref.watch(inventoryRepositoryProvider).assignedToMe(),
    );

final FutureProviderFamily<MovementDocument, int> receptionDocumentProvider =
    FutureProvider.autoDispose.family<MovementDocument, int>(
      (ref, id) => ref.watch(inventoryRepositoryProvider).receptionDocument(id),
    );

final FutureProviderFamily<List<ReceiverOption>, String> receiversProvider =
    FutureProvider.autoDispose.family<List<ReceiverOption>, String>(
      (ref, search) => ref.watch(inventoryRepositoryProvider).receivers(search),
    );
