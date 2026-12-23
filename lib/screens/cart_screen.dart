import 'package:flutter/material.dart';
import 'package:orvana/core/constants/app_constants.dart';
import 'package:orvana/core/routes/app_routes.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/providers/cart_provider.dart';
import 'package:orvana/screens/checkout_screen.dart';
import 'package:orvana/widgets/custom_button.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _couponCtrl = TextEditingController();
  double _discount = 0;
  String? _appliedCoupon;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  void _applyCoupon(double subtotal) {
    final code = _couponCtrl.text.trim().toUpperCase();
    if (code == 'WELCOME50') {
      if (subtotal >= 500) {
        setState(() {
          _discount = 50;
          _appliedCoupon = 'WELCOME50';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تطبيق كود WELCOME50 — خصم 50 ج.م!'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الكود متاح للطلبات فوق 500 ج.م فقط'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كود الخصم غير صحيح'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final subtotal = cart.subtotal;
    final bool isFreeShipping = subtotal >= 1000;
    final double shippingFee = cart.items.isEmpty ? 0 : (isFreeShipping ? 0 : 50);
    final double effectiveDiscount = subtotal >= 500 ? _discount : 0;
    final double finalTotal =
    (subtotal + shippingFee - effectiveDiscount).clamp(0, double.infinity);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('سلة التسوق'),
        actions: [
          if (cart.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                cart.clearCart();
                setState(() {
                  _discount = 0;
                  _appliedCoupon = null;
                  _couponCtrl.clear();
                });
              },
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 42,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'سلتك فارغة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navyPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'ابدأ بإضافة منتجات تعجبك وستظهر هنا.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.mainShell,
                        (_) => false,
                  );
                },
                child: const Text(
                  'ابدأ التسوق',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      )
          : Column(
        children: [
          // شريط التوصيل المجاني
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 16,
            ),
            color: isFreeShipping
                ? AppColors.success.withOpacity(0.12)
                : AppColors.primaryBlue.withOpacity(0.08),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFreeShipping
                      ? Icons.check_circle_outline
                      : Icons.local_shipping_outlined,
                  size: 18,
                  color: isFreeShipping
                      ? AppColors.success
                      : AppColors.primaryBlue,
                ),
                const SizedBox(width: 8),
                Text(
                  isFreeShipping
                      ? 'مبروك! حصلت على توصيل مجاني 🎉'
                      : 'أضف ${(1000 - subtotal).toStringAsFixed(0)} ${AppConstants.currency} للحصول على توصيل مجاني',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isFreeShipping
                        ? AppColors.success
                        : AppColors.navyPrimary,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final item = cart.items[i];
                return Card(
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            item.product.imageUrl,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 64,
                              height: 64,
                              color: AppColors.scaffoldLight,
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                color: AppColors.navyPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.totalPrice.toStringAsFixed(0)} ${AppConstants.currency}',
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  cart.decrementQuantity(item.product.id),
                              icon:
                              const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${item.quantity}'),
                            IconButton(
                              onPressed: () =>
                                  cart.incrementQuantity(item.product.id),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ملخص السلة + كوبون الخصم
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // حقل كوبون الخصم
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: TextField(
                            controller: _couponCtrl,
                            decoration: InputDecoration(
                              hintText: 'كود الخصم (مثال: WELCOME50)',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.navyPrimary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(80, 42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => _applyCoupon(subtotal),
                        child: const Text('تطبيق'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _summaryRow('المجموع الفرعي', subtotal),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الشحن', style: TextStyle(fontSize: 14)),
                      Text(
                        isFreeShipping
                            ? 'مجاني'
                            : '${shippingFee.toStringAsFixed(0)} ${AppConstants.currency}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isFreeShipping ? AppColors.success : null,
                        ),
                      ),
                    ],
                  ),
                  if (effectiveDiscount > 0 && _appliedCoupon != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'خصم ($_appliedCoupon)',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.success,
                          ),
                        ),
                        Text(
                          '-${effectiveDiscount.toStringAsFixed(0)} ${AppConstants.currency}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Divider(height: 20),
                  _summaryRow('الإجمالي', finalTotal, isTotal: true),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'إتمام الطلب',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CheckoutScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 16 : 14,
          ),
        ),
        Text(
          '${value.toStringAsFixed(0)} ${AppConstants.currency}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 16 : 14,
            color: isTotal ? AppColors.primaryBlue : null,
          ),
        ),
      ],
    );
  }
}