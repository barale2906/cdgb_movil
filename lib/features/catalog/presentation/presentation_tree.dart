import 'package:sga_bojanini/core/catalog/product_presentation.dart';

/// Presentaciones que pueden contener a [id]: todas menos ella y las que
/// cuelgan de ella.
List<ProductPresentation> possibleParentPresentations(
  List<ProductPresentation> all,
  int? id,
) {
  if (id == null) return all;
  final excluded = {id};
  var grew = true;
  while (grew) {
    grew = false;
    for (final item in all) {
      if (excluded.contains(item.parentId) && excluded.add(item.id)) {
        grew = true;
      }
    }
  }
  return [
    for (final item in all)
      if (!excluded.contains(item.id)) item,
  ];
}

/// Unidades base de una presentación de la que caben [perParent] en
/// [parent]; `null` si no divide exactamente.
int? childFactor(ProductPresentation parent, int? perParent) {
  final total = parent.factorToBase?.round() ?? 0;
  if (perParent == null || perParent < 1 || total % perParent != 0) {
    return null;
  }
  final factor = total ~/ perParent;
  return factor < 1 ? null : factor;
}
