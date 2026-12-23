import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:orvana/models/cart_item_model.dart';
import 'package:orvana/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartProvider extends ChangeNotifier {
  static const String _cartKey = 'cart_items';
  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => List.unmodifiable(_items);

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get shippingFee => _items.isEmpty ? 0 : 50;

  double get total => subtotal + shippingFee;

  int get totalItemsCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  CartProvider() {
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_cartKey);
    if (jsonStr != null) {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        _items
          ..clear()
          ..addAll(decoded.map((e) {
            final map = Map<String, dynamic>.from(e);
            return CartItemModel(
              product: ProductModel.fromJson(Map<String, dynamic>.from(map['product'])),
              quantity: map['quantity'] as int,
            );
          }));
        notifyListeners();
      }
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items
        .map((item) => {
      'product': item.product.toJson(),
      'quantity': item.quantity,
    })
        .toList());
    await prefs.setString(_cartKey, encoded);
  }

  void addToCart(ProductModel product, {int quantity = 1}) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItemModel(product: product, quantity: quantity));
    }
    _saveCart();
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      _saveCart();
      notifyListeners();
    }
  }

  void decrementQuantity(String productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      _saveCart();
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _items.removeWhere((i) => i.product.id == productId);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }
}