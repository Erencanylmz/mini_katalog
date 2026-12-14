import 'package:material_ui/material_ui.dart';

import '../models/cart.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/category_chips.dart';
import '../widgets/gradient_button.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_widgets.dart';

/// Ürün detay sayfası. Ürün, Route Arguments ile bu sayfaya gelir.
/// Üstteki büyük görsel alanı kaydırınca küçülür (SliverAppBar).
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            stretch: true,
            backgroundColor: AppTheme.background,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: () => Navigator.pop(context),
              ),
            ),
            leadingWidth: 60,
            actions: const [
              Center(child: CartIconButton()),
              SizedBox(width: 16),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.1),
                    radius: 0.85,
                    colors: [Color(0xFF3B2F85), AppTheme.background],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(40, 100, 40, 36),
                child: Hero(
                  tag: 'product-image-${product.id}',
                  child: ProductImage(product.detailImage),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _DetailContent(product: product)),
        ],
      ),
      bottomNavigationBar: _AddToCartBar(product: product),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kategori etiketi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0x337C5CFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CategoryChips.iconFor(product.category),
                  size: 14,
                  color: AppTheme.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  product.category,
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            product.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            product.tagline,
            style: const TextStyle(color: AppTheme.textGrey),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (product.rating > 0) ...[
                StarRating(rating: product.rating),
                const SizedBox(width: 6),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(),
              GradientText(
                product.formattedPrice,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const _Heading('Açıklama'),
          const SizedBox(height: 8),
          _ExpandableText(text: product.description),
          if (product.specs.isNotEmpty) ...[
            const SizedBox(height: 26),
            const _Heading('Özellikler'),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final spec in product.specs)
                  Expanded(child: _SpecTile(spec: spec)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Uzun açıklamayı kısaltır; "Devamını oku" ile animasyonlu açılır.
class _ExpandableText extends StatefulWidget {
  const _ExpandableText({required this.text});

  final String text;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isLong = widget.text.length > 140;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Text(
            widget.text,
            maxLines: _expanded || !isLong ? null : 3,
            overflow: _expanded || !isLong
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.textGrey, height: 1.6),
          ),
        ),
        if (isLong)
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _expanded ? 'Daha az göster' : 'Devamını oku',
                style: const TextStyle(
                  color: AppTheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Alt bar: adet seçici + "Sepete Ekle" butonu.
/// Ekledikten sonra buton kısa süre "Eklendi" olarak değişir.
class _AddToCartBar extends StatefulWidget {
  const _AddToCartBar({required this.product});

  final Product product;

  @override
  State<_AddToCartBar> createState() => _AddToCartBarState();
}

class _AddToCartBarState extends State<_AddToCartBar> {
  int _quantity = 1;
  bool _added = false;

  void _changeQuantity(int delta) {
    final next = _quantity + delta;
    if (next < 1 || next > 10) return;
    setState(() => _quantity = next);
  }

  void _addToCart() {
    cart.add(widget.product, quantity: _quantity);
    setState(() => _added = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.surfaceHigh)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              // Adet seçici
              Container(
                height: 54,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceHigh,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _changeQuantity(-1),
                      icon: const Icon(Icons.remove_rounded,
                          color: Colors.white),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Text(
                        '$_quantity',
                        key: ValueKey(_quantity),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _changeQuantity(1),
                      icon: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  onPressed: _addToCart,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: _added
                        ? const Row(
                            key: ValueKey('added'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded),
                              SizedBox(width: 8),
                              Text('Eklendi'),
                            ],
                          )
                        : const Row(
                            key: ValueKey('add'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.shopping_bag_rounded),
                              SizedBox(width: 8),
                              Text('Sepete Ekle'),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({required this.spec});

  final ProductSpec spec;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            spec.label,
            style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
          ),
          const SizedBox(height: 4),
          Text(
            spec.value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
