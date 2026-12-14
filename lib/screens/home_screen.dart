import 'package:material_ui/material_ui.dart';

import '../data/product_repository.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/category_chips.dart';
import '../widgets/entrance_animation.dart';
import '../widgets/gradient_button.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_carousel.dart';

/// Ana sayfa: karşılama, arama, kampanya slider'ı, kategoriler ve ürünler.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _allCategory = 'Tümü';

  final TextEditingController _searchController = TextEditingController();

  List<Product> _products = [];
  bool _isLoading = true;
  String? _error;
  String _sourceName = '';
  bool _isOfflineData = false;
  String _query = '';
  String _selectedCategory = _allCategory;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final result = await ProductRepository.loadProducts();
      if (!mounted) return;
      setState(() {
        _products = result.products;
        _sourceName = result.sourceName;
        _isOfflineData = result.isOfflineData;
        _error = null;
        _isLoading = false;
        if (!_categories.contains(_selectedCategory)) {
          _selectedCategory = _allCategory;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Ürünler yüklenemedi.\n$e';
        _isLoading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _loadProducts();
  }

  /// Set kullanarak tekrar etmeyen kategori listesi oluşturulur.
  List<String> get _categories {
    final categories = <String>{_allCategory};
    for (final product in _products) {
      categories.add(product.category);
    }
    return categories.toList();
  }

  /// Arama metni ve seçili kategoriye göre filtrelenmiş ürünler.
  List<Product> get _filteredProducts {
    final query = _query.trim().toLowerCase();
    return _products.where((product) {
      final matchesCategory = _selectedCategory == _allCategory ||
          product.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.tagline.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _openDetail(Product product) {
    // Route Arguments: seçilen ürün detay sayfasına gönderilir.
    Navigator.pushNamed(context, AppRoutes.detail, arguments: product);
  }

  void _quickAdd(Product product) {
    cart.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.secondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${product.name} sepete eklendi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'Sepete git',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingSkeleton();

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 56, color: AppTheme.textGrey),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textGrey),
              ),
              const SizedBox(height: 20),
              GradientButton(
                onPressed: _retry,
                child: const Text('Tekrar dene'),
              ),
            ],
          ),
        ),
      );
    }

    final products = _filteredProducts;

    // Aşağı çekerek ürünleri yeniden yükleme.
    return RefreshIndicator(
      color: AppTheme.primary,
      backgroundColor: AppTheme.surface,
      onRefresh: _loadProducts,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSearchField(),
            const SizedBox(height: 20),
            const PromoCarousel(),
            const SizedBox(height: 22),
            const _SectionTitle('Kategoriler'),
            const SizedBox(height: 12),
            CategoryChips(
              categories: _categories,
              selected: _selectedCategory,
              onSelected: (category) =>
                  setState(() => _selectedCategory = category),
            ),
            const SizedBox(height: 22),
            _buildProductsHeader(products.length),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: products.isEmpty
                  ? _buildEmptyResult()
                  : _isGridView
                      ? _buildProductGrid(products)
                      : _buildProductList(products),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba 👋',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
              ),
              SizedBox(height: 2),
              GradientText(
                'Mini Katalog',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const CartIconButton(),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      textInputAction: TextInputAction.search,
      style: const TextStyle(color: Colors.white),
      cursorColor: AppTheme.secondary,
      decoration: InputDecoration(
        hintText: 'Telefon, laptop, kulaklık ara...',
        hintStyle: const TextStyle(color: AppTheme.textGrey),
        prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textGrey),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, color: AppTheme.textGrey),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
        filled: true,
        fillColor: AppTheme.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.surfaceHigh),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildProductsHeader(int count) {
    final info = _isOfflineData
        ? 'Çevrimdışı • örnek veriler'
        : '$count ürün • $_sourceName';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Ürünler'),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    _isOfflineData
                        ? Icons.cloud_off_rounded
                        : Icons.cloud_done_rounded,
                    size: 14,
                    color: _isOfflineData ? Colors.orange : AppTheme.textGrey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    info,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Izgara / liste görünümü arasında geçiş
        Material(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _isGridView = !_isGridView),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) =>
                    RotationTransition(turns: animation, child: child),
                child: Icon(
                  _isGridView
                      ? Icons.view_agenda_rounded
                      : Icons.grid_view_rounded,
                  key: ValueKey(_isGridView),
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductGrid(List<Product> products) {
    return GridView.builder(
      key: const ValueKey('grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.66,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return EntranceAnimation(
          key: ValueKey('g${product.id}'),
          index: index,
          child: ProductCard(
            product: product,
            onTap: () => _openDetail(product),
            onAdd: () => _quickAdd(product),
          ),
        );
      },
    );
  }

  Widget _buildProductList(List<Product> products) {
    return ListView.separated(
      key: const ValueKey('list'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: products.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = products[index];
        return EntranceAnimation(
          key: ValueKey('l${product.id}'),
          index: index,
          child: ProductListTile(
            product: product,
            onTap: () => _openDetail(product),
            onAdd: () => _quickAdd(product),
          ),
        );
      },
    );
  }

  Widget _buildEmptyResult() {
    return const Padding(
      key: ValueKey('empty'),
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: AppTheme.textGrey),
            SizedBox(height: 10),
            Text(
              'Aramana uygun ürün bulunamadı',
              style: TextStyle(color: AppTheme.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
