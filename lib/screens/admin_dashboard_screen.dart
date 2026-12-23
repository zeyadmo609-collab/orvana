import 'package:flutter/material.dart';
import 'package:orvana/core/constants/app_constants.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/models/product_model.dart';
import 'package:orvana/providers/order_provider.dart';
import 'package:orvana/providers/product_provider.dart';
import 'package:provider/provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final totalRevenue = orderProvider.orders.fold<double>(
      0,
          (sum, order) => sum + order.total,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.navyDark,
          foregroundColor: Colors.white,
          title: const Text('لوحة تحكم الأدمن'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.primaryBlueLight,
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'المنتجات'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'الطلبات'),
            ],
          ),
        ),
        body: Column(
          children: [
            // كروت الإحصائيات
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _statCard(
                    'المنتجات',
                    '${productProvider.products.length}',
                    Icons.shopping_bag_outlined,
                  ),
                  const SizedBox(width: 8),
                  _statCard(
                    'الطلبات',
                    '${orderProvider.orders.length}',
                    Icons.local_shipping_outlined,
                  ),
                  const SizedBox(width: 8),
                  _statCard(
                    'المبيعات',
                    '${totalRevenue.toStringAsFixed(0)} ${AppConstants.currency}',
                    Icons.payments_outlined,
                  ),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                children: [
                  // تاب المنتجات
                  ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 84),
                    itemCount: productProvider.products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final p = productProvider.products[i];
                      return Card(
                        elevation: 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              p.imageUrl,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 48,
                                height: 48,
                                color: AppColors.scaffoldLight,
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: AppColors.navyPrimary,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${p.brand} • ${p.price.toStringAsFixed(0)} ${AppConstants.currency}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('حذف المنتج'),
                                  content: Text(
                                    'هل أنت متأكد من حذف "${p.name}"؟',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('إلغاء'),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.error,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        productProvider.deleteProduct(p.id);
                                        Navigator.pop(ctx);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text('تم حذف ${p.name}'),
                                            duration:
                                            const Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                      child: const Text('حذف'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),

                  // تاب الطلبات
                  orderProvider.orders.isEmpty
                      ? const Center(child: Text('لا توجد طلبات حتى الآن'))
                      : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 84),
                    itemCount: orderProvider.orders.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final order = orderProvider.orders[i];
                      final dateStr =
                          '${order.createdAt.year}-${order.createdAt.month.toString().padLeft(2, '0')}-${order.createdAt.day.toString().padLeft(2, '0')}';

                      return Card(
                        elevation: 0.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'طلب #${order.id}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  DropdownButton<String>(
                                    value: order.status,
                                    underline: const SizedBox(),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'قيد التجهيز',
                                        child: Text('قيد التجهيز'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'تم الشحن',
                                        child: Text('تم الشحن'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'تم التوصيل',
                                        child: Text('تم التوصيل'),
                                      ),
                                    ],
                                    onChanged: (newStatus) {
                                      if (newStatus != null) {
                                        orderProvider.updateOrderStatus(
                                          order.id,
                                          newStatus,
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'تم تحديث حالة الطلب #${order.id} إلى "$newStatus"',
                                            ),
                                            duration: const Duration(
                                              seconds: 1,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'التاريخ: $dateStr • ${order.paymentMethod}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order.city} — ${order.address}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const Divider(height: 14),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'عدد المنتجات: ${order.items.length}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    '${order.total.toStringAsFixed(0)} ${AppConstants.currency}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          onPressed: () => _showAddProductDialog(context, productProvider),
          icon: const Icon(Icons.add),
          label: const Text('منتج جديد'),
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryBlue, size: 22),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddProductDialog(
      BuildContext context,
      ProductProvider productProvider,
      ) {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final imageCtrl = TextEditingController();
    String selectedCategoryId = productProvider.categories.isNotEmpty
        ? productProvider.categories.first.id
        : 'c1';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة منتج جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'اسم المنتج'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: brandCtrl,
                  decoration: const InputDecoration(labelText: 'الماركة'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'السعر'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'القسم'),
                  items: productProvider.categories
                      .map(
                        (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() => selectedCategoryId = v);
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: imageCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رابط الصورة (اختياري)',
                    hintText: 'https://...',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'الوصف'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size(90, 40),
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                if (name.isEmpty || price <= 0) return;

                final imageUrl = imageCtrl.text.trim().isNotEmpty
                    ? imageCtrl.text.trim()
                    : 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400';

                productProvider.addProduct(
                  ProductModel(
                    id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    brand: brandCtrl.text.trim().isEmpty
                        ? 'ORVANA'
                        : brandCtrl.text.trim().toUpperCase(),
                    categoryId: selectedCategoryId,
                    description: descCtrl.text.trim().isEmpty
                        ? 'منتج جديد متوفر في أورفانا.'
                        : descCtrl.text.trim(),
                    price: price,
                    imageUrl: imageUrl,
                    isNewArrival: true,
                    isFlashDeal: true,
                  ),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم إضافة "$name" بنجاح'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }
}