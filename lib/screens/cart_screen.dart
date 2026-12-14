import 'package:material_ui/material_ui.dart';

import '../models/cart.dart';
import '../models/product.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/entrance_animation.dart';
import '../widgets/gradient_button.dart';
import '../widgets/product_image.dart';

/// Sepet sayfası (simülasyon). Sepet değiştikçe sayfa yeniden çizilir.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final items = cart.items;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTheme.background,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leadingWidth: 60,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: () => Navigator.pop(context),
              ),
            ),
            title: const Text(
              'Sepetim',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            actions: [
              if (items.isNotEmpty)
                TextButton.icon(
                  onPressed: cart.clear,
                  icon: const Icon(
                    Icons.delete_sweep_rounded,
                    color: AppTheme.pink,
                  ),
                  label: const Text(
                    'Temizle',
                    style: TextStyle(color: AppTheme.pink),
                  ),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: items.isEmpty
              ? const _EmptyCart()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: items.length + 1,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    // İlk satır: ücretsiz kargo ilerleme kartı
                    if (index == 0) return const _FreeShippingProgress();
                    final item = items[index - 1];
                    return EntranceAnimation(
                      key: ValueKey(item.product.id),
                      index: index,
                      child: _CartItemTile(item: item),
                    );
                  },
                ),
          bottomNavigationBar: items.isEmpty ? null : const _OrderSummary(),
        );
      },
    );
  }
}

/// "Ücretsiz kargoya $X kaldı" kartı ve animasyonlu ilerleme çubuğu.
class _FreeShippingProgress extends StatelessWidget {
  const _FreeShippingProgress();

  @override
  Widget build(BuildContext context) {
    const limit = CartModel.freeShippingLimit;
    final progress = (cart.totalPrice / limit).clamp(0.0, 1.0).toDouble();
    final remaining = limit - cart.totalPrice;
    final reached = remaining <= 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                reached
                    ? Icons.local_shipping_rounded
                    : Icons.local_shipping_outlined,
                color: reached ? AppTheme.secondary : AppTheme.textGrey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reached
                      ? 'Tebrikler! Kargo ücretsiz 🎉'
                      : 'Ücretsiz kargoya ${Product.formatPrice(remaining)} kaldı',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: AppTheme.surfaceHigh,
                valueColor: const AlwaysStoppedAnimation(AppTheme.secondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;

    // Sola kaydırarak ürünü sepetten silme.
    return Dismissible(
      key: ValueKey('dismiss-${product.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => cart.remove(product),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppTheme.pink,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.surfaceHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ProductImage(product.image),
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
                  const SizedBox(height: 6),
                  Text(
                    Product.formatPrice(item.totalPrice),
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            _QuantityStepper(item: item),
          ],
        ),
      ),
    );
  }
}

/// Dikey adet seçici: + / adet / −
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _StepButton(
            icon: Icons.add_rounded,
            onTap: () => cart.add(item.product),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              '${item.quantity}',
              key: ValueKey(item.quantity),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _StepButton(
            icon: item.quantity == 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: () => cart.decrease(item.product),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}

/// Alt kısımdaki sipariş özeti ve "Siparişi Tamamla" butonu.
class _OrderSummary extends StatelessWidget {
  const _OrderSummary();

  @override
  Widget build(BuildContext context) {
    final shipping = cart.shippingCost;

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SummaryRow(
                label: 'Ara toplam (${cart.totalCount} ürün)',
                value: Product.formatPrice(cart.totalPrice),
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Kargo',
                value: shipping == 0
                    ? 'Ücretsiz'
                    : Product.formatPrice(shipping),
                valueColor: shipping == 0 ? AppTheme.secondary : null,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: AppTheme.surfaceHigh, height: 1),
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Toplam',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  GradientText(
                    Product.formatPrice(cart.grandTotal),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GradientButton(
                onPressed: () => _checkout(context),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Siparişi Tamamla'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkout(BuildContext context) {
    final total = Product.formatPrice(cart.grandTotal);
    // Sepet boşalınca bu widget ekrandan kalkacağı için
    // navigator'ı önceden alıyoruz.
    final navigator = Navigator.of(context);
    cart.clear();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Onay ikonu "patlayarak" büyür.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  gradient: AppTheme.mainGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 52,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Siparişin alındı!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Toplam $total • Bu bir eğitim simülasyonudur, ödeme alınmadı.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textGrey),
            ),
            const SizedBox(height: 24),
            GradientButton(
              onPressed: () =>
                  navigator.popUntil(ModalRoute.withName(AppRoutes.home)),
              child: const Text('Alışverişe devam et'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppTheme.textGrey)),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Boş sepet görünümü: ikon yumuşakça büyüyerek gelir.
class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.surfaceHigh, width: 2),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 60,
                  color: AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sepetin şu an boş',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Beğendiğin ürünleri ekleyerek alışverişe başla.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textGrey),
            ),
            const SizedBox(height: 28),
            GradientButton(
              onPressed: () => Navigator.popUntil(
                context,
                ModalRoute.withName(AppRoutes.home),
              ),
              child: const Text('Alışverişe başla'),
            ),
          ],
        ),
      ),
    );
  }
}
