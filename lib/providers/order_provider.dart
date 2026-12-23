import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:orvana/models/cart_item_model.dart';
import 'package:orvana/models/order_model.dart';
import 'package:orvana/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderProvider extends ChangeNotifier {
  static const String _ordersKey = 'saved_orders';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<OrderModel> _orders = [];
  StreamSubscription? _ordersSub;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  OrderProvider() {
    _loadLocalOrders();
    _listenToOrders();
  }

  @override
  void dispose() {
    _ordersSub?.cancel();
    super.dispose();
  }

  /// تحميل النسخة المحلية مؤقتاً لحين وصول بيانات السيرفر
  Future<void> _loadLocalOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_ordersKey);
    if (jsonStr != null) {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List && _orders.isEmpty) {
        _orders
          ..clear()
          ..addAll(
            decoded.map((e) => _orderFromMap(Map<String, dynamic>.from(e))),
          );
        notifyListeners();
      }
    }
  }

  Future<void> _saveLocalOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_orders.map(_orderToMap).toList());
    await prefs.setString(_ordersKey, encoded);
  }

  /// الاستماع اللحظي للطلبات من Cloud Firestore
  void _listenToOrders() {
    _ordersSub = _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
        _orders
          ..clear()
          ..addAll(snapshot.docs.map((doc) => _orderFromMap(doc.data())));
        _saveLocalOrders();
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Firestore orders stream error: $e');
      },
    );
  }

  Map<String, dynamic> _orderToMap(OrderModel order) {
    return {
      'id': order.id,
      'items': order.items
          .map((item) => {
        'product': item.product.toJson(),
        'quantity': item.quantity,
      })
          .toList(),
      'subtotal': order.subtotal,
      'shippingFee': order.shippingFee,
      'total': order.total,
      'city': order.city,
      'address': order.address,
      'paymentMethod': order.paymentMethod,
      'status': order.status,
      'createdAt': order.createdAt.toIso8601String(),
    };
  }

  OrderModel _orderFromMap(Map<String, dynamic> map) {
    final itemsList = (map['items'] as List).map((e) {
      final itemMap = Map<String, dynamic>.from(e);
      return CartItemModel(
        product: ProductModel.fromJson(
          Map<String, dynamic>.from(itemMap['product']),
        ),
        quantity: itemMap['quantity'] as int,
      );
    }).toList();

    return OrderModel(
      id: map['id'] as String,
      items: itemsList,
      subtotal: (map['subtotal'] as num).toDouble(),
      shippingFee: (map['shippingFee'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      city: map['city'] as String,
      address: map['address'] as String,
      paymentMethod: map['paymentMethod'] as String,
      status: map['status'] as String? ?? 'قيد التجهيز',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  OrderModel placeOrder({
    required List<CartItemModel> items,
    required double subtotal,
    required double shippingFee,
    required double total,
    required String city,
    required String address,
    required String paymentMethod,
  }) {
    final now = DateTime.now();
    final uniqueSuffix = now.millisecondsSinceEpoch.toString().substring(7);
    final order = OrderModel(
      id: 'ORV-$uniqueSuffix',
      items: List.from(items),
      subtotal: subtotal,
      shippingFee: shippingFee,
      total: total,
      city: city,
      address: address,
      paymentMethod: paymentMethod,
      createdAt: now,
    );

    // تحديث الواجهة فوراً وحفظ محلي
    _orders.insert(0, order);
    _saveLocalOrders();
    notifyListeners();

    // رفع الطلب على Cloud Firestore
    _firestore
        .collection('orders')
        .doc(order.id)
        .set(_orderToMap(order))
        .catchError((e) {
      debugPrint('Failed to upload order to Firestore: $e');
    });

    return order;
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    final old = _orders[index];
    _orders[index] = OrderModel(
      id: old.id,
      items: old.items,
      subtotal: old.subtotal,
      shippingFee: old.shippingFee,
      total: old.total,
      city: old.city,
      address: old.address,
      paymentMethod: old.paymentMethod,
      status: newStatus,
      createdAt: old.createdAt,
    );
    _saveLocalOrders();
    notifyListeners();

    // تحديث الحالة على Cloud Firestore
    _firestore
        .collection('orders')
        .doc(orderId)
        .update({'status': newStatus}).catchError((e) {
      debugPrint('Failed to update order status in Firestore: $e');
    });
  }
}