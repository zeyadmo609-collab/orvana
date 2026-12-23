import 'package:flutter/material.dart';
import 'package:orvana/core/constants/app_constants.dart';
import 'package:orvana/core/routes/app_routes.dart';
import 'package:orvana/core/theme/app_colors.dart';
import 'package:orvana/core/utils/validators.dart';
import 'package:orvana/providers/auth_provider.dart';
import 'package:orvana/providers/cart_provider.dart';
import 'package:orvana/providers/order_provider.dart';
import 'package:orvana/providers/theme_provider.dart';
import 'package:orvana/screens/card_payment_sheet.dart';
import 'package:orvana/widgets/city_picker_sheet.dart';
import 'package:orvana/widgets/custom_button.dart';
import 'package:orvana/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _couponCtrl = TextEditingController();
  String _paymentMethod = 'الدفع عند الاستلام';
  double _discount = 0;
  String? _appliedCoupon;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.phone.isNotEmpty) {
      _phoneCtrl.text = user.phone;
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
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

  Future<void> _confirmOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    final city = context.read<ThemeProvider>().selectedCity;
    final user = context.read<AuthProvider>().currentUser;
    final subtotal = cart.subtotal;
    final bool isFreeShipping = subtotal >= 1000;
    final double shippingFee = isFreeShipping ? 0 : 50;
    final double effectiveDiscount = subtotal >= 500 ? _discount : 0;
    final double finalTotal =
    (subtotal + shippingFee - effectiveDiscount).clamp(0, double.infinity);

    // لو اختار الدفع بالبطاقة افتح نافذة Paymob الأول
    if (_paymentMethod == 'بطاقة بنكية (فيزا / ماستركارد)') {
      final paid = await CardPaymentSheet.show(
        context,
        amount: finalTotal,
        email: user?.email ?? '',
        phone: _phoneCtrl.text.trim(),
        customerName: user?.name ?? 'Orvana User',
      );
      if (!paid || !mounted) return;
    }

    final order = context.read<OrderProvider>().placeOrder(
      items: cart.items,
      subtotal: subtotal,
      shippingFee: shippingFee,
      total: finalTotal,
      city: city,
      address: '${_addressCtrl.text.trim()} - هاتف: ${_phoneCtrl.text.trim()}',
      paymentMethod: _paymentMethod,
    );

    cart.clearCart();

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            SizedBox(width: 8),
            Text('تم تأكيد الطلب'),
          ],
        ),
        content: Text(
          'تم استلام طلبك رقم #${order.id} بنجاح.\nسيتم التوصيل إلى $city.\nالإجمالي: ${finalTotal.toStringAsFixed(0)} ${AppConstants.currency}',
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.orders,
                    (route) => route.isFirst,
              );
            },
            child: const Text('متابعة طلباتي'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final city = context.watch<ThemeProvider>().selectedCity;
    final subtotal = cart.subtotal;
    final bool isFreeShipping = subtotal >= 1000;
    final double shippingFee = isFreeShipping ? 0 : 50;
    final double effectiveDiscount = subtotal >= 500 ? _discount : 0;
    final double finalTotal =
    (subtotal + shippingFee - effectiveDiscount).clamp(0, double.infinity);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text('إتمام الطلب'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'بيانات التوصيل',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.location_city,
                  color: AppColors.primaryBlue,
                ),
                title: const Text('المدينة'),
                subtitle: Text(city),
                trailing: TextButton(
                  onPressed: () => CityPickerSheet.show(context),
                  child: const Text('تغيير'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _addressCtrl,
              label: 'العنوان بالتفصيل',
              hint: 'الشارع، رقم العمارة، الدور، الشقة',
              prefixIcon: const Icon(Icons.location_on_outlined),
              validator: (v) => Validators.requiredField(v, 'العنوان بالتفصيل'),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _phoneCtrl,
              label: 'رقم الهاتف',
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.phone_outlined),
              validator: (v) => Validators.requiredField(v, 'رقم الهاتف'),
            ),
            const SizedBox(height: 20),
            const Text(
              'طريقة الدفع',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'الدفع عند الاستلام',
                    groupValue: _paymentMethod,
                    activeColor: AppColors.primaryBlue,
                    title: const Text('الدفع عند الاستلام (كاش)'),
                    secondary: const Icon(Icons.payments_outlined),
                    onChanged: (v) => setState(() => _paymentMethod = v!),
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    value: 'بطاقة بنكية (فيزا / ماستركارد)',
                    groupValue: _paymentMethod,
                    activeColor: AppColors.primaryBlue,
                    title: const Text('بطاقة بنكية (فيزا / ماستركارد)'),
                    secondary: const Icon(Icons.credit_card_outlined),
                    onChanged: (v) => setState(() => _paymentMethod = v!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // حقل كوبون الخصم
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _couponCtrl,
                      decoration: InputDecoration(
                        hintText: 'كود الخصم (مثال: WELCOME50)',
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12),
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
                    minimumSize: const Size(84, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _applyCoupon(subtotal),
                  child: const Text('تطبيق'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _row('المجموع الفرعي', subtotal),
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
                    const Divider(height: 16),
                    _row('الإجمالي النهائي', finalTotal, isTotal: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'تأكيد الطلب',
              icon: Icons.check_circle_outline,
              onPressed: _confirmOrder,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 15 : 14,
          ),
        ),
        Text(
          '${value.toStringAsFixed(0)} ${AppConstants.currency}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 15 : 14,
            color: isTotal ? AppColors.primaryBlue : null,
          ),
        ),
      ],
    );
  }
}