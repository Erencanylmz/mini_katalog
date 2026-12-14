import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import 'product_image.dart';
import 'rating_widgets.dart';

/// Görselin arkasındaki hafif ışıklı zemin.
const BoxDecoration _imageBackground = BoxDecoration(
  gradient: RadialGradient(
    radius: 0.85,
    colors: [Color(0xFF2E3156), AppTheme.surface],
  ),
  borderRadius: BorderRadius.all(Radius.circular(16)),
);

/// GridView içinde kullanılan ürün kartı.
/// Basılınca hafifçe küçülür; sağ alttaki + ile direkt sepete ekler.
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.surfaceHigh),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: 'product-image-${product.id}',
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          clipBehavior: Clip.antiAlias,
                          decoration: _imageBackground,
                          child: ProductImage(product.image),
                        ),
                      ),
                    ),
                    if (product.rating > 0)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: RatingBadge(rating: product.rating),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.formattedPrice,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  AddToCartMiniButton(onTap: widget.onAdd),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Liste görünümünde kullanılan yatay ürün kartı.
class ProductListTile extends StatelessWidget {
  const ProductListTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Hero(
                tag: 'product-image-${product.id}',
                child: Container(
                  width: 88,
                  height: 88,
                  padding: const EdgeInsets.all(6),
                  clipBehavior: Clip.antiAlias,
                  decoration: _imageBackground,
                  child: ProductImage(product.image),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    if (product.rating > 0) ...[
                      const SizedBox(height: 6),
                      StarRating(rating: product.rating, size: 14),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      product.formattedPrice,
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              AddToCartMiniButton(onTap: onAdd),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradyanlı küçük "+" butonu. Basıldığında kısa bir büyüme efekti yapar.
class AddToCartMiniButton extends StatefulWidget {
  const AddToCartMiniButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<AddToCartMiniButton> createState() => _AddToCartMiniButtonState();
}

class _AddToCartMiniButtonState extends State<AddToCartMiniButton> {
  bool _bump = false;

  void _handleTap() {
    widget.onTap();
    setState(() => _bump = true);
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _bump = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _bump ? 1.3 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            gradient: AppTheme.mainGradient,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
