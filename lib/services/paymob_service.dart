import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymobService {
  // أول ما تجيب بيانات حسابك من Paymob حطها هنا وغيّر isTestMode إلى false
  static const bool isTestMode = true;
  static const String apiKey = 'YOUR_PAYMOB_API_KEY';
  static const String integrationId = 'YOUR_CARD_INTEGRATION_ID';
  static const String iframeId = 'YOUR_IFRAME_ID';

  static const String _baseUrl = 'https://accept.paymob.com/api';

  /// توليد رابط صفحة الدفع (Iframe URL) في الوضع الحقيقي
  static Future<String> getPaymentUrl({
    required double amountEgp,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    if (isTestMode) {
      await Future.delayed(const Duration(seconds: 1));
      return 'TEST_MODE';
    }

    final int amountCents = (amountEgp * 100).round();

    // 1. Auth Token
    final authRes = await http.post(
      Uri.parse('$_baseUrl/auth/tokens'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'api_key': apiKey}),
    );
    if (authRes.statusCode != 201) {
      throw Exception('فشل الاتصال بخادم الدفع (Auth)');
    }
    final String authToken = jsonDecode(authRes.body)['token'];

    // 2. Order Registration
    final orderRes = await http.post(
      Uri.parse('$_baseUrl/ecommerce/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'auth_token': authToken,
        'delivery_needed': 'false',
        'amount_cents': amountCents.toString(),
        'currency': 'EGP',
        'items': [],
      }),
    );
    if (orderRes.statusCode != 201) {
      throw Exception('فشل إنشاء طلب الدفع (Order)');
    }
    final int orderId = jsonDecode(orderRes.body)['id'];

    // 3. Payment Key Request
    final keyRes = await http.post(
      Uri.parse('$_baseUrl/acceptance/payment_keys'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'auth_token': authToken,
        'amount_cents': amountCents.toString(),
        'expiration': 3600,
        'order_id': orderId.toString(),
        'billing_data': {
          'apartment': 'NA',
          'email': email.isNotEmpty ? email : 'customer@orvana.com',
          'floor': 'NA',
          'first_name': firstName.isNotEmpty ? firstName : 'Orvana',
          'street': 'NA',
          'building': 'NA',
          'phone_number': phone.isNotEmpty ? phone : '+201000000000',
          'shipping_method': 'NA',
          'postal_code': 'NA',
          'city': 'Cairo',
          'country': 'EG',
          'last_name': lastName.isNotEmpty ? lastName : 'User',
          'state': 'NA',
        },
        'currency': 'EGP',
        'integration_id': int.tryParse(integrationId) ?? 0,
      }),
    );
    if (keyRes.statusCode != 201) {
      throw Exception('فشل توليد مفتاح الدفع (Payment Key)');
    }
    final String paymentKey = jsonDecode(keyRes.body)['token'];

    return 'https://accept.paymob.com/api/acceptance/iframes/$iframeId?payment_token=$paymentKey';
  }
}
