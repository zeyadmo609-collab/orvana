import 'package:flutter/material.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/providers/product_provider.dart';
import 'package:orvana/screens/product_list_screen.dart';
import 'package:provider/provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const Map<String, String> _categoryImages = {
    'c1': 'https://images.unsplash.com/photo-1445205170230-053b83016050?w=600',
    'c2': 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=600',
    'c3': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=600',
    'c4': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
    'c5': 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600',
    'c6': 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=600',
    'c7': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=600',
    'c8': 'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=600',
    'c9': 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=600',
    'c10': 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?w=600',
  };

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<ProductProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('كل الأقسام'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final imageUrl = _categoryImages[cat.id];

          return Card(
            clipBehavior: Clip.antiAlias,
            elevation: 1.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // صورة القسم + الاسم + عدد المنتجات
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductListScreen(category: cat),
                      ),
                    );
                  },
                  child: SizedBox(
                    height: 112,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl != null)
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppColors.navyPrimary,
                            ),
                          )
                        else
                          Container(color: AppColors.navyPrimary),
                        // تدرج كحلي لوضوح النص
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.navyDark.withOpacity(0.88),
                                AppColors.navyDark.withOpacity(0.35),
                              ],
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  IconData(
                                    cat.iconCodePoint,
                                    fontFamily: 'MaterialIcons',
                                  ),
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      cat.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${cat.productsCount} منتج',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // الأقسام الفرعية (Chips)
                if (cat.subCategories.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cat.subCategories.map((sub) {
                        return ActionChip(
                          backgroundColor:
                          AppColors.primaryBlue.withOpacity(0.06),
                          side: BorderSide(
                            color: AppColors.primaryBlue.withOpacity(0.15),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          label: Text(
                            sub,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.navyPrimary,
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductListScreen(category: cat),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}