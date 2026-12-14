import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../models/product.dart';

/// Ürünlerin hangi API'den çekileceği.
enum ProductSource { dummyJson, fakeStore }

/// Yükleme sonucunu ve verinin nereden geldiğini birlikte döndürür.
class ProductLoadResult {
  const ProductLoadResult({
    required this.products,
    required this.sourceName,
    this.isOfflineData = false,
  });

  final List<Product> products;
  final String sourceName;

  /// true ise internet/API'ye ulaşılamamış, yerel yedek veri gösteriliyordur.
  final bool isOfflineData;
}

/// Ürün verisini sağlayan sınıf.
///
/// Ekstra paket (http) kullanılmadığı için istekler Dart SDK'sının
/// kendi `dart:io` kütüphanesindeki [HttpClient] ile yapılır.
///
/// Sıra: seçili API → diğer API → yerel JSON (assets/data/products.json)
class ProductRepository {
  ProductRepository._();

  /// Kaynağı değiştirmek için bu satırı düzenleyin:
  /// ProductSource.dummyJson  veya  ProductSource.fakeStore
  static const ProductSource source = ProductSource.dummyJson;

  static const String _dummyJsonBase = 'https://dummyjson.com/products';
  static const String _fakeStoreUrl = 'https://fakestoreapi.com/products';
  static const String _localPath = 'assets/data/products.json';

  /// DummyJSON'dan çekilecek kategoriler (uygulama elektronik kataloğu).
  static const List<String> _dummyJsonCategories = [
    'smartphones',
    'laptops',
    'tablets',
    'mobile-accessories',
  ];

  static Future<ProductLoadResult> loadProducts() async {
    final order = source == ProductSource.dummyJson
        ? [ProductSource.dummyJson, ProductSource.fakeStore]
        : [ProductSource.fakeStore, ProductSource.dummyJson];

    for (final item in order) {
      try {
        final products = item == ProductSource.dummyJson
            ? await _loadFromDummyJson()
            : await _loadFromFakeStore();
        if (products.isNotEmpty) {
          return ProductLoadResult(
            products: products,
            sourceName:
                item == ProductSource.dummyJson ? 'DummyJSON' : 'Fake Store API',
          );
        }
      } catch (_) {
        // Bu kaynak başarısız oldu, sıradakini dene.
      }
    }

    return ProductLoadResult(
      products: await _loadFromAssets(),
      sourceName: 'Yerel veri',
      isOfflineData: true,
    );
  }

  // ---------------------------------------------------------------------------

  static Future<List<Product>> _loadFromDummyJson() async {
    const fields =
        'title,description,category,price,rating,stock,brand,thumbnail,images';

    // Kategoriler paralel olarak istenir.
    final responses = await Future.wait(
      _dummyJsonCategories.map(
        (category) =>
            _getJson('$_dummyJsonBase/category/$category?select=$fields'),
      ),
    );

    final products = <Product>[];
    for (final data in responses) {
      final list = (data as Map<String, dynamic>)['products'] as List<dynamic>;
      products.addAll(
        list.map((e) => Product.fromDummyJson(e as Map<String, dynamic>)),
      );
    }
    return products;
  }

  static Future<List<Product>> _loadFromFakeStore() async {
    final data = await _getJson(_fakeStoreUrl) as List<dynamic>;
    return data
        .map((e) => Product.fromFakeStoreJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Product>> _loadFromAssets() async {
    final rawJson = await rootBundle.loadString(_localPath);
    final data = jsonDecode(rawJson) as Map<String, dynamic>;
    final list = data['products'] as List<dynamic>;
    return list
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Verilen adrese GET isteği atar ve cevabı JSON olarak çözer.
  static Future<dynamic> _getJson(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response =
          await request.close().timeout(const Duration(seconds: 15));
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}: $url');
      }
      return jsonDecode(body);
    } finally {
      client.close();
    }
  }
}
