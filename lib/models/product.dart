/// Ürünün teknik özelliklerinden biri (ör. "Puan" - "4.5 / 5").
class ProductSpec {
  const ProductSpec({required this.label, required this.value});

  final String label;
  final String value;

  factory ProductSpec.fromJson(Map<String, dynamic> json) {
    return ProductSpec(
      label: json['label'] as String,
      value: json['value'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
      };
}

/// Katalogdaki bir ürünü temsil eden model sınıfı.
///
/// Üç farklı JSON biçiminden nesne oluşturulabilir:
/// - [Product.fromDummyJson]  → https://dummyjson.com/products
/// - [Product.fromFakeStoreJson] → https://fakestoreapi.com/products
/// - [Product.fromJson] → uygulamanın kendi biçimi (yerel yedek veri)
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    this.largeImage,
    this.rating = 0,
    this.specs = const [],
  });

  final int id;
  final String name;
  final String tagline;
  final String description;
  final double price;
  final String category;

  /// Listede gösterilen görsel (URL veya asset yolu).
  final String image;

  /// Detay sayfasında gösterilen büyük görsel (yoksa [image] kullanılır).
  final String? largeImage;

  /// 0-5 arası puan (0 ise gösterilmez).
  final double rating;

  final List<ProductSpec> specs;

  String get detailImage => largeImage ?? image;

  String get formattedPrice => formatPrice(price);

  // ---------------------------------------------------------------------------
  // DummyJSON
  // ---------------------------------------------------------------------------
  factory Product.fromDummyJson(Map<String, dynamic> json) {
    final images = (json['images'] as List<dynamic>? ?? []).cast<String>();
    final category = categoryLabel(json['category'] as String? ?? '');
    final brand = json['brand'] as String?;
    final rating = (json['rating'] as num?)?.toDouble() ?? 0;
    final stock = json['stock'] as num?;

    return Product(
      id: json['id'] as int,
      name: json['title'] as String,
      tagline: brand ?? category,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      category: category,
      image: json['thumbnail'] as String? ??
          (images.isNotEmpty ? images.first : ''),
      largeImage: images.isNotEmpty ? images.first : null,
      rating: rating,
      specs: [
        ProductSpec(label: 'Puan', value: '${rating.toStringAsFixed(1)} / 5'),
        ProductSpec(label: 'Stok', value: '${stock ?? '-'} adet'),
        if (brand != null) ProductSpec(label: 'Marka', value: brand),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Fake Store API
  // ---------------------------------------------------------------------------
  factory Product.fromFakeStoreJson(Map<String, dynamic> json) {
    final category = categoryLabel(json['category'] as String? ?? '');
    final rating = json['rating'] as Map<String, dynamic>?;
    final rate = (rating?['rate'] as num?)?.toDouble() ?? 0;
    final count = rating?['count'] as num? ?? 0;

    return Product(
      id: json['id'] as int,
      name: json['title'] as String,
      tagline: category,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      category: category,
      image: json['image'] as String? ?? '',
      rating: rate,
      specs: [
        ProductSpec(label: 'Puan', value: '${rate.toStringAsFixed(1)} / 5'),
        ProductSpec(label: 'Yorum', value: '$count'),
        ProductSpec(label: 'Kategori', value: category),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Uygulamanın kendi JSON biçimi (assets/data/products.json)
  // ---------------------------------------------------------------------------
  factory Product.fromJson(Map<String, dynamic> json) {
    final rawSpecs = json['specs'] as List<dynamic>? ?? [];
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      tagline: json['tagline'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String? ?? 'Diğer',
      image: json['image'] as String,
      largeImage: json['largeImage'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      specs: rawSpecs
          .map((e) => ProductSpec.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tagline': tagline,
        'description': description,
        'price': price,
        'category': category,
        'image': image,
        if (largeImage != null) 'largeImage': largeImage,
        'rating': rating,
        'specs': specs.map((s) => s.toJson()).toList(),
      };

  // ---------------------------------------------------------------------------
  // Yardımcılar
  // ---------------------------------------------------------------------------

  /// API'den gelen İngilizce kategori adlarını Türkçe etikete çevirir.
  static String categoryLabel(String raw) {
    const labels = {
      // DummyJSON
      'smartphones': 'Telefon',
      'laptops': 'Bilgisayar',
      'tablets': 'Tablet',
      'mobile-accessories': 'Aksesuar',
      // Fake Store API
      'electronics': 'Elektronik',
      'jewelery': 'Takı',
      "men's clothing": 'Erkek Giyim',
      "women's clothing": 'Kadın Giyim',
    };
    final label = labels[raw];
    if (label != null) return label;
    if (raw.isEmpty) return 'Diğer';
    final text = raw.replaceAll('-', ' ');
    return text[0].toUpperCase() + text.substring(1);
  }

  /// 1599 -> "$1,599", 9.99 -> "$9.99"
  static String formatPrice(double value) {
    final parts = value.toStringAsFixed(2).split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    final decimalPart = parts[1];
    return decimalPart == '00'
        ? '\$$integerPart'
        : '\$$integerPart.$decimalPart';
  }
}
