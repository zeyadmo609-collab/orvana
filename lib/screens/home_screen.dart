import 'dart:async';
import 'package:flutter/material.dart';
import 'package:orvana/core/constants/app_constants.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/data/mock_data.dart';
import 'package:orvana/models/product_model.dart';
import 'package:orvana/providers/cart_provider.dart';
import 'package:orvana/providers/favorites_provider.dart';
import 'package:orvana/providers/product_provider.dart';
import 'package:orvana/providers/theme_provider.dart';
import 'package:orvana/screens/notifications_screen.dart';
import 'package:orvana/screens/product_details_screen.dart';
import 'package:orvana/screens/product_list_screen.dart';
import 'package:orvana/widgets/city_picker_sheet.dart';
import 'package:orvana/widgets/product_card.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  Duration _flashRemaining = const Duration(hours: 7, minutes: 3, seconds: 48);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_flashRemaining.inSeconds > 0) {
          _flashRemaining -= const Duration(seconds: 1);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final favProvider = context.watch<FavoritesProvider>();
    final cartProvider = context.read<CartProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final city = themeProvider.selectedCity;

    final isSearching = productProvider.searchQuery.isNotEmpty;
    final flashDeals = productProvider.flashDeals;
    final bestSellers = productProvider.bestSellers;
    final newArrivals =
    productProvider.products.where((p) => p.isNewArrival).toList();
    final recommended = productProvider.products;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => CityPickerSheet.show(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.radio_button_unchecked, size: 18, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    AppConstants.appName,
                    style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 13, color: Colors.white70),
                  const SizedBox(width: 2),
                  Text(
                    'التوصيل إلى: $city',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const Icon(Icons.keyboard_arrow_down,
                      size: 16, color: Colors.white70),
                ],
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            onPressed: () => themeProvider.toggleTheme(),
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // شريط البحث
            TextField(
              onChanged: productProvider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'ابحث عن منتجات، علامات تجارية...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: isSearching
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => productProvider.setSearchQuery(''),
                )
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            if (isSearching) ...[
              Text(
                'نتائج البحث عن "${productProvider.searchQuery}"',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildProductGrid(
                context,
                productProvider.filteredProducts,
                favProvider,
                cartProvider,
              ),
            ] else ...[
              // البانر الرئيسي "تقنية تُلهمك"
              Container(
                width: double.infinity,
                height: 175,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.navyDark, AppColors.primaryBlue],
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'تقنية تُلهمك',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'خصم حتى 30% على السماعات والساعات الذكية',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlueLight,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(110, 36),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: () {
                                final electronics = productProvider.categories
                                    .firstWhere((c) => c.id == 'c2');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductListScreen(category: electronics),
                                  ),
                                );
                              },
                              child: const Text(
                                'تسوق الآن',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
                            fit: BoxFit.cover,
                            height: double.infinity,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.headphones,
                              size: 64,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // شريط التوصيل المجاني
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryBlue.withOpacity(0.2),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_shipping_outlined,
                        color: AppColors.primaryBlue, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'توصيل مجاني للطلبات فوق 1,000 ج.م',
                      style: TextStyle(
                        color: AppColors.navyPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // تسوق حسب القسم
              const Text(
                'تسوّق حسب القسم',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: productProvider.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final cat = productProvider.categories[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductListScreen(category: cat),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: 72,
                        child: Column(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.primaryBlue.withOpacity(0.15),
                                ),
                              ),
                              child: Icon(
                                IconData(
                                  cat.iconCodePoint,
                                  fontFamily: 'MaterialIcons',
                                ),
                                color: AppColors.navyPrimary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              cat.name,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, height: 1.2),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // عروض البرق بالعداد التنازلي
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.navyDark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.bolt, color: Colors.amber, size: 22),
                            SizedBox(width: 4),
                            Text(
                              'عروض البرق',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'ينتهي خلال ${_formatDuration(_flashRemaining)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 250,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: flashDeals.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final product = flashDeals[i];
                          return SizedBox(
                            width: 165,
                            child: ProductCard(
                              product: product,
                              isFavorite: favProvider.isFavorite(product.id),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailsScreen(product: product),
                                  ),
                                );
                              },
                              onFavoriteTap: () =>
                                  favProvider.toggleFavorite(product),
                              onAddToCart: () {
                                cartProvider.addToCart(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                    Text('تم إضافة ${product.name} للسلة'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // عروض اليوم
              const Text(
                'عروض اليوم',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildProductGrid(context, flashDeals, favProvider, cartProvider),
              const SizedBox(height: 22),

              // الأكثر مبيعاً
              const Text(
                'الأكثر مبيعاً',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildProductGrid(context, bestSellers, favProvider, cartProvider),
              const SizedBox(height: 22),

              // العلامات الرائجة
              const Text(
                'علامات رائجة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: MockData.trendingBrands.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final brand = MockData.trendingBrands[i];
                    return ActionChip(
                      label: Text(brand),
                      onPressed: () => productProvider.setSearchQuery(brand),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              // وصل حديثاً
              if (newArrivals.isNotEmpty) ...[
                const Text(
                  'وصل حديثاً',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildProductGrid(
                    context, newArrivals, favProvider, cartProvider),
                const SizedBox(height: 22),
              ],

              // مقترحة لك
              const Text(
                'مقترحة لك',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildProductGrid(context, recommended, favProvider, cartProvider),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(
      BuildContext context,
      List<ProductModel> products,
      FavoritesProvider favProvider,
      CartProvider cartProvider,
      ) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('لا توجد منتجات مطابقة لبحثك')),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (_, i) {
        final product = products[i];
        return ProductCard(
          product: product,
          isFavorite: favProvider.isFavorite(product.id),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(product: product),
              ),
            );
          },
          onFavoriteTap: () => favProvider.toggleFavorite(product),
          onAddToCart: () {
            cartProvider.addToCart(product);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم إضافة ${product.name} للسلة'),
                duration: const Duration(seconds: 1),
                backgroundColor: AppColors.success,
              ),
            );
          },
        );
      },
    );
  }
}