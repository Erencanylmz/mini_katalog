import 'package:flutter_test/flutter_test.dart';

import 'package:mini_katalog/models/product.dart';

void main() {
  test('DummyJSON verisi Product nesnesine çevriliyor', () {
    final product = Product.fromDummyJson({
      'id': 121,
      'title': 'iPhone 5s',
      'description': 'Açıklama',
      'category': 'smartphones',
      'price': 199.99,
      'rating': 2.83,
      'stock': 25,
      'brand': 'Apple',
      'thumbnail': 'https://cdn.dummyjson.com/thumb.webp',
      'images': ['https://cdn.dummyjson.com/1.webp'],
    });

    expect(product.name, 'iPhone 5s');
    expect(product.category, 'Telefon');
    expect(product.tagline, 'Apple');
    expect(product.formattedPrice, '\$199.99');
    expect(product.image, 'https://cdn.dummyjson.com/thumb.webp');
    expect(product.detailImage, 'https://cdn.dummyjson.com/1.webp');
  });

  test('Fake Store verisi Product nesnesine çevriliyor', () {
    final product = Product.fromFakeStoreJson({
      'id': 1,
      'title': 'Backpack',
      'price': 109.95,
      'description': 'Açıklama',
      'category': "men's clothing",
      'image': 'https://fakestoreapi.com/img/1.jpg',
      'rating': {'rate': 3.9, 'count': 120},
    });

    expect(product.category, 'Erkek Giyim');
    expect(product.specs.first.value, '3.9 / 5');
    expect(product.detailImage, product.image);
  });

  test('Yerel JSON biçimi: fromJson / toJson', () {
    final product = Product.fromJson({
      'id': 1,
      'name': 'Test',
      'tagline': 'Deneme',
      'description': 'Açıklama',
      'price': 1599,
      'category': 'Kulaklık',
      'image': 'assets/images/test.png',
      'specs': [
        {'label': 'Renk', 'value': 'Siyah'},
      ],
    });

    expect(product.formattedPrice, '\$1,599');
    expect(product.toJson()['name'], 'Test');
    expect(Product.fromJson(product.toJson()).price, 1599.0);
  });
}
