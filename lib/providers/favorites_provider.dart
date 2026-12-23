import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:orvana/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  static const String _favKey = 'favorites_list';
  final List<ProductModel> _favorites = [];

  List<ProductModel> get favorites => List.unmodifiable(_favorites);

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_favKey);
    if (jsonStr != null) {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        _favorites
          ..clear()
          ..addAll(decoded.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e))));
        notifyListeners();
      }
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_favorites.map((p) => p.toJson()).toList());
    await prefs.setString(_favKey, encoded);
  }

  bool isFavorite(String productId) {
    return _favorites.any((p) => p.id == productId);
  }

  void toggleFavorite(ProductModel product) {
    final index = _favorites.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(product);
    }
    _saveFavorites();
    notifyListeners();
  }
}