import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/features/warehouse/data/location.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_admin_repository.dart';

final FutureProviderFamily<WarehouseSummary, int> warehouseByIdProvider =
    FutureProvider.autoDispose.family<WarehouseSummary, int>(
      (ref, id) => ref.watch(warehouseAdminRepositoryProvider).warehouse(id),
    );

final FutureProviderFamily<Zone, int> zoneByIdProvider = FutureProvider
    .autoDispose
    .family<Zone, int>(
      (ref, id) => ref.watch(warehouseAdminRepositoryProvider).zone(id),
    );

final FutureProviderFamily<Location, int> locationByIdProvider = FutureProvider
    .autoDispose
    .family<Location, int>(
      (ref, id) => ref.watch(warehouseAdminRepositoryProvider).location(id),
    );

final FutureProviderFamily<List<AuthUser>, int> warehouseUsersProvider =
    FutureProvider.autoDispose.family<List<AuthUser>, int>(
      (ref, id) => ref.watch(warehouseAdminRepositoryProvider).users(id),
    );
