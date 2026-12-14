import 'package:flutter/foundation.dart';

import 'product.dart';

/// Sepetteki tek bir satır: ürün + adet.
class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final Product product;
  int quantity;

  double get totalPrice => product.price * quantity;
}

/// Basit sepet yönetimi (simülasyon).
/// Sepet değiştiğinde [notifyListeners] çağrılır; ekranlar
/// `ListenableBuilder` ile bu değişikliği dinleyip kendini günceller.
class CartModel extends ChangeNotifier {
  // Map: ürün id'si -> sepet satırı
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  int get totalCount =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold<double>(0, (sum, item) => sum + item.totalPrice);

  /// Bu tutarın üzerindeki siparişlerde kargo ücretsiz (simülasyon).
  static const double freeShippingLimit = 500;
  static const double shippingFee = 29.99;

  double get shippingCost =>
      isEmpty || totalPrice >= freeShippingLimit ? 0 : shippingFee;

  double get grandTotal => totalPrice + shippingCost;

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  /// Ürünü sepete ekler. [quantity] ile birden fazla adet eklenebilir.
  void add(Product product, {int quantity = 1}) {
    final existing = _items[product.id];
    if (existing == null) {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    } else {
      existing.quantity += quantity;
    }
    notifyListeners();
  }

  void decrease(Product product) {
    final existing = _items[product.id];
    if (existing == null) return;
    if (existing.quantity > 1) {
      existing.quantity--;
    } else {
      _items.remove(product.id);
    }
    notifyListeners();
  }

  void remove(Product product) {
    _items.remove(product.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

/// Uygulama genelinde kullanılan tek sepet nesnesi.
final CartModel cart = CartModel();
