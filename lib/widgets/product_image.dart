import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Ürün görselini gösterir.
/// Yol "http" ile başlıyorsa internetten (Image.network),
/// değilse uygulama içinden (Image.asset) yüklenir.
class ProductImage extends StatelessWidget {
  const ProductImage(
    this.path, {
    super.key,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;

  bool get _isNetwork => path.startsWith('http');

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return _placeholder();

    if (_isNetwork) {
      return Image.network(
        path,
        fit: fit,
        width: width,
        height: height,
        // Görsel yüklenince yumuşakça belirsin.
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return SizedBox(
      width: width,
      height: height,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.textGrey,
        ),
      ),
    );
  }
}
