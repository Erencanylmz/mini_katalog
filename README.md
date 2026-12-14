# Mini Katalog Uygulaması

Flutter Günlük Eğitimi kapsamında geliştirilen, ürünlerin bir API'den çekilip listelendiği, detaylarının görüntülendiği ve sepete eklenebildiği basit bir **mobil katalog uygulaması**.

## Kısa Açıklama

Uygulama üç ana ekrandan oluşur:

- **Ana Sayfa:** Arama kutusu, otomatik kayan kampanya slider'ı, ikonlu kategori filtreleri ve `GridView` ile ürün kartları. Izgara/liste görünümü arasında geçiş yapılabilir, aşağı çekerek liste yenilenebilir.
- **Ürün Detayı:** Kaydırınca küçülen büyük görsel alanı, yıldızlı puan, açılır-kapanır açıklama, özellik kutuları, adet seçici ve "Sepete Ekle" butonu
- **Sepet:** Adet artırma/azaltma, kaydırarak silme, ücretsiz kargo ilerleme çubuğu, sipariş özeti ve animasyonlu sipariş onayı (simülasyon)

### Tasarım ve Efektler

- Koyu tema, mor → turkuaz gradyan renk paleti (`lib/theme/app_theme.dart`)
- Yükleme sırasında yanıp sönen iskelet ekran
- Kartların sırayla aşağıdan belirmesi, basınca küçülme efekti
- Karttaki **+** butonuyla tek dokunuşta sepete ekleme
- Sepet rozetinin ürün eklenince "zıplaması"
- Ürün görselinin detay sayfasına uçarak geçmesi (Hero animasyonu)
- "Sepete Ekle" butonunun kısa süre "Eklendi ✓" olarak değişmesi
- Sipariş onayında büyüyerek gelen onay ikonu

Ürünler **DummyJSON** API'sinden çekilir. **Fake Store API** de desteklenir. Yönerge gereği ekstra paket kullanılmamıştır: HTTP istekleri `http` paketi yerine Dart SDK'sının kendi `dart:io` kütüphanesindeki `HttpClient` ile yapılır.

## Veri Kaynakları

| Kaynak | Adres | Kullanım |
|---|---|---|
| DummyJSON (varsayılan) | `https://dummyjson.com/products` | Telefon, bilgisayar, tablet, aksesuar kategorileri |
| Fake Store API | `https://fakestoreapi.com/products` | Alternatif kaynak |
| Yerel JSON | `assets/data/products.json` | İnternet yoksa yedek veri |

Yükleme sırası: **seçili API → diğer API → yerel JSON.** Böylece uygulama internet olmadan da açılır.

Kaynağı değiştirmek için `lib/data/product_repository.dart` dosyasındaki satırı düzenleyin:

```dart
static const ProductSource source = ProductSource.dummyJson; // veya ProductSource.fakeStore
```

Bu veriler eğitim ve demo amaçlıdır, gerçek bir e-ticaret altyapısını temsil etmez.

## Kullanılan Konular

| Konu | Nerede? |
|---|---|
| Stateless / Stateful widget | `HomeScreen` (Stateful), diğer ekranlar (Stateless) |
| Named Routes + `MaterialPageRoute` | `lib/main.dart` → `onGenerateRoute` |
| `Navigator.push` / `pop` | Ürün kartı → detay, sepet ikonu → sepet |
| Route Arguments | Seçilen ürün `arguments` ile detay sayfasına gönderilir |
| Model sınıfı, `fromJson` / `toJson` | `lib/models/product.dart` (`fromDummyJson`, `fromFakeStoreJson`, `fromJson`) |
| API'den veri çekme | `lib/data/product_repository.dart` (`HttpClient`) |
| `GridView.builder` | Ana sayfadaki ürün kartları |
| `ListView.builder` / `separated` | Liste görünümü, kategori çipleri, sepet |
| `PageView` + `Timer` | Kampanya slider'ı |
| Animasyonlar | `AnimatedContainer`, `AnimatedSwitcher`, `AnimatedScale`, `TweenAnimationBuilder`, `Hero`, `SliverAppBar` |
| `Image.network` / `Image.asset` | API görselleri / yerel görseller (`lib/widgets/product_image.dart`) |
| Arama ve filtreleme | Arama kutusu + kategori çipleri |
| Basit state güncelleme | `setState` (arama, filtre) ve `ChangeNotifier` ile sepet |
| List, Set, Map | Ürün listesi, kategori kümesi, sepet haritası |

## Kullanılan Flutter Sürümü

- **Flutter:** 3.24 (stable) ve üzeri
- **Dart:** 3.x

> Kendi sürümünüzü görmek için: `flutter --version`

## Klasör Yapısı

```
mini_katalog/
├── assets/
│   ├── data/
│   │   └── products.json             # Yedek (çevrimdışı) ürün verisi
│   └── images/                       # Yedek (çevrimdışı) ürün görselleri
├── lib/
│   ├── data/
│   │   └── product_repository.dart   # API / yerel JSON'dan ürünleri okur
│   ├── models/
│   │   ├── cart.dart                 # Sepet modeli (ChangeNotifier)
│   │   └── product.dart              # Ürün modeli
│   ├── routes/
│   │   └── app_routes.dart           # Sayfa adları
│   ├── screens/
│   │   ├── cart_screen.dart          # Sepet sayfası
│   │   ├── home_screen.dart          # Ana sayfa
│   │   └── product_detail_screen.dart# Ürün detay sayfası
│   ├── theme/
│   │   └── app_theme.dart            # Renkler ve tema
│   ├── widgets/
│   │   ├── cart_icon_button.dart     # Animasyonlu rozetli sepet ikonu
│   │   ├── category_chips.dart       # İkonlu kategori seçici
│   │   ├── entrance_animation.dart   # Kartların belirme animasyonu
│   │   ├── gradient_button.dart      # Gradyan buton, gradyan yazı
│   │   ├── loading_skeleton.dart     # Yükleme iskeleti
│   │   ├── product_card.dart         # Ürün kartı (ızgara + liste)
│   │   ├── product_image.dart        # Ağ/asset görsel gösterici
│   │   ├── promo_carousel.dart       # Kampanya slider'ı
│   │   └── rating_widgets.dart       # Puan rozeti, yıldızlar
│   └── main.dart                     # Giriş noktası ve yönlendirmeler
├── screenshots/                      # Uygulama ekran görüntüleri
├── test/
│   └── widget_test.dart              # Model testleri
├── pubspec.yaml
└── README.md
```

## Çalıştırma Adımları (Windows)

1. Flutter ve Android araçlarını kontrol edin:
   ```powershell
   flutter doctor
   ```
2. Projeyi klonlayın ve klasöre girin:
   ```powershell
   git clone https://github.com/KULLANICI_ADI/mini_katalog.git
   cd mini_katalog
   ```
3. Android platform klasörünü oluşturun (yalnızca ilk seferde):
   ```powershell
   flutter create . --project-name mini_katalog --platforms=android
   ```
4. `android/app/src/main/AndroidManifest.xml` dosyasında `<application` satırının **üstüne** internet izni ekleyin:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
5. Bağımlılıkları yükleyin:
   ```powershell
   flutter pub get
   ```
6. Android Studio → Device Manager'dan emülatörü başlatın ve uygulamayı çalıştırın:
   ```powershell
   flutter run
   ```

Testleri çalıştırmak için: `flutter test`

## Ekran Görüntüleri

| Ana Sayfa | Ürün Detayı | Sepet | Boş Sepet |
|---|---|---|---|
| ![Ana Sayfa](screenshots/home.png) | ![Detay](screenshots/detail.png) | ![Sepet](screenshots/cart.png) | ![Boş Sepet](screenshots/cart_empty.png) |
