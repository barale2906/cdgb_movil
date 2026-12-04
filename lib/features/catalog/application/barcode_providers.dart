import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/features/catalog/data/barcode_image.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_repository.dart';

final FutureProviderFamily<BarcodeImage?, int> barcodeImageProvider =
    FutureProvider.autoDispose.family<BarcodeImage?, int>(
      (ref, productId) => ref.watch(barcodeRepositoryProvider).image(productId),
    );
