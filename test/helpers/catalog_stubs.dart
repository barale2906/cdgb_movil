import 'fake_http_adapter.dart';
import 'fixtures.dart';

/// Detalle del producto 5 como producto simple (el de la muestra es un kit),
/// con una clasificación que pide registro sanitario.
Map<String, dynamic> simpleProductBody() {
  final data = Map<String, dynamic>.of(
    fixture('catalog/product_detail_response.json')['data']
        as Map<String, dynamic>,
  );
  data['product_type'] = 'simple';
  data['components'] = <dynamic>[];
  return envelope(data);
}

/// Listas de referencia que piden las pantallas del catálogo.
void stubCatalogLists(FakeHttpAdapter adapter) {
  adapter
    ..on(
      'GET',
      '/generic-products',
      body: fixture('catalog/products_list_response.json'),
    )
    ..on(
      'GET',
      '/categories',
      body: fixture('catalog/categories_response.json'),
    )
    ..on(
      'GET',
      '/units-of-measure',
      body: fixture('catalog/units_response.json'),
    )
    ..on(
      'GET',
      '/product-classifications',
      body: fixture('catalog/classifications_response.json'),
    )
    ..on(
      'GET',
      '/presentations',
      body: fixture('catalog/presentations_catalog_response.json'),
    )
    ..on(
      'GET',
      '/generic-products/5/presentations',
      body: fixture('catalog/product_presentations_response.json'),
    );
}
