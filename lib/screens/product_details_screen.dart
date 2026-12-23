import 'package:flutter/material.dart';
import 'package:orvana/core/constants/app_constants.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/core/theme/app_text_styles.dart';
import 'package:orvana/models/product_model.dart';
import 'package:orvana/providers/cart_provider.dart';
import 'package:orvana/providers/favorites_provider.dart';
import 'package:orvana/widgets/custom_button.dart';
import 'package:provider/provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final favProvider = context.watch<FavoritesProvider>();
    final isFav = favProvider.isFavorite(product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand),
        actions: [
          IconButton(
            onPressed: () => favProvider.toggleFavorite(product),
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? AppColors.discountBadge : Colors.white,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                product.imageUrl,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    height: 240,
                    width: double.infinity,
                    color: AppColors.surfaceLight,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 240,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 96,
                        color: AppColors.navyPrimary,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  product.brand,
                  style: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: AppColors.starGold, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${product.rating} (${product.reviewsCount} تقييم)',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              style: AppTextStyles.headlineMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${product.price.toStringAsFixed(0)} ${AppConstants.currency}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                if (product.oldPrice != null) ...[
                  Text(
                    '${product.oldPrice!.toStringAsFixed(0)} ${AppConstants.currency}',
                    style: AppTextStyles.oldPrice.copyWith(fontSize: 15),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.discountBadge,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'خصم ${product.discountPercent}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            const Text('الوصف', style: AppTextStyles.titleMedium),
            const SizedBox(height: 6),
            Text(
              product.description,
              style: AppTextStyles.bodyMedium.copyWith(height: 1.6, fontSize: 14),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('الكمية:', style: AppTextStyles.titleMedium),
                const SizedBox(width: 16),
                IconButton.outlined(
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '$_quantity',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton.outlined(
                  onPressed: () => setState(() => _quantity++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomButton(
            text: 'أضف إلى السلة',
            icon: Icons.add_shopping_cart,
            onPressed: () {
              context.read<CartProvider>().addToCart(product, quantity: _quantity);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم إضافة ${product.name} إلى السلة'),
                  backgroundColor: AppColors.success,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}