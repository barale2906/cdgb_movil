import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/presentation_tree.dart';

import '../../helpers/fixtures.dart';

void main() {
  List<ProductPresentation> load(String name) => [
    for (final json in fixture('catalog/$name.json')['data'] as List)
      ProductPresentation.fromJson(json as Map<String, dynamic>),
  ];

  test('lee la jerarquía y la presentación de compra', () {
    final child = load('product_presentations_response')[1];

    expect(
      (child.parentId, child.quantityPerParent, child.level, child.sortOrder),
      (20, 10, 2, 1),
    );
    expect(
      load('product_presentations_response').first.isPurchaseDefault,
      true,
    );
    expect(
      load('presentations_catalog_response').first.isPurchaseDefault,
      false,
    );
  });

  test('el factor de una hija debe dividir exactamente a la superior', () {
    final box = load('presentations_catalog_response').first;

    expect(childFactor(box, 10), 10);
    expect(childFactor(box, 3), isNull);
    expect(childFactor(box, 200), isNull);
    expect(childFactor(box, 0), isNull);
    expect(childFactor(box, null), isNull);
  });

  test('una presentación no puede colgar de sí misma ni de sus hijas', () {
    final all = load('presentations_catalog_response');

    expect(possibleParentPresentations(all, 20).map((p) => p.id), [22]);
    expect(possibleParentPresentations(all, null), hasLength(3));
  });

  test('volver al primer nivel envía los nulos', () {
    final json = const PresentationDraft(
      name: 'Blíster',
      code: 'BLI',
      unitId: 7,
      factorToBase: 10,
    ).toJson();

    expect(json, containsPair('parent_id', null));
    expect(json, containsPair('quantity_per_parent', null));
    expect(json, isNot(contains('is_active')));
  });
}
