import 'package:flutter/material.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/models/category_model.dart';
import 'package:orvana/providers/cart_provider.dart';
import 'package:orvana/providers/favorites_provider.dart';
import 'package:orvana/providers/product_provider.dart';
import 'package:orvana/screens/product_details_screen.dart';
import 'package:orvana/widgets/product_card.dart';
import 'package:provider/provider.dart';

class ProductListScreen extends StatelessWidget {
  final CategoryModel category;

  const ProductListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final favProvider = context.watch<FavoritesProvider>();
    final cartProvider = context.read<CartProvider>();

    final products = productProvider.products
        .where((p) => p.categoryId == category.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: Text(category.name),
      ),
      body: products.isEmpty
          ? const Center(
        child: Text('لا توجد منتجات في هذا القسم حالياً'),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(16),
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
      ),
    );
  }
}
