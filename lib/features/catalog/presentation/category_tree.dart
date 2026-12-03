import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';

/// Categorías que pueden ser superiores de [categoryId]: todas menos ella y
/// las que cuelgan de ella (formarían un ciclo, que el servidor no revisa).
List<ProductCategory> possibleParents(
  List<ProductCategory> all,
  int? categoryId,
) {
  if (categoryId == null) return all;
  final excluded = {categoryId};
  var grew = true;
  while (grew) {
    grew = false;
    for (final category in all) {
      if (excluded.contains(category.parentId) && excluded.add(category.id)) {
        grew = true;
      }
    }
  }
  return [
    for (final category in all)
      if (!excluded.contains(category.id)) category,
  ];
}
