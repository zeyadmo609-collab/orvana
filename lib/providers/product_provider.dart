import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:orvana/data/mock_data.dart';
import 'package:orvana/models/category_model.dart';
import 'package:orvana/models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<ProductModel> _products = List.from(MockData.products);
  final List<CategoryModel> _categories = List.from(MockData.categories);
  StreamSubscription? _productsSub;

  String _searchQuery = '';
  String? _selectedCategoryId;

  List<ProductModel> get products => _products;
  List<CategoryModel> get categories => _categories;
  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;

  List<ProductModel> get flashDeals =>
      _products.where((p) => p.isFlashDeal).toList();
  List<ProductModel> get bestSellers =>
      _products.where((p) => p.isBestSeller).toList();
  List<ProductModel> get newArrivals =>
      _products.where((p) => p.isNewArrival).toList();

  ProductProvider() {
    _listenToProducts();
  }

  @override
  void dispose() {
    _productsSub?.cancel();
    super.dispose();
  }

  /// الاستماع اللحظي للمنتجات من Cloud Firestore
  void _listenToProducts() {
    _productsSub = _firestore.collection('products').snapshots().listen(
          (snapshot) async {
        if (snapshot.docs.isEmpty) {
          // لو مجموعة products فاضية في Firestore، ارفع المنتجات المبدئية مرة واحدة
          await _seedInitialProducts();
          return;
        }
        _products
          ..clear()
          ..addAll(
            snapshot.docs.map((doc) => ProductModel.fromJson(doc.data())),
          );
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Firestore products stream error: $e');
      },
    );
  }

  /// رفع بيانات MockData.products تلقائياً عند أول تشغيل
  Future<void> _seedInitialProducts() async {
    try {
      final batch = _firestore.batch();
      for (final product in MockData.products) {
        final ref = _firestore.collection('products').doc(product.id);
        batch.set(ref, product.toJson());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Failed to seed products to Firestore: $e');
    }
  }

  List<ProductModel> get filteredProducts {
    return _products.where((product) {
      final matchesCategory = _selectedCategoryId == null ||
          product.categoryId == _selectedCategoryId;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<ProductModel> byCategory(String categoryId) {
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    notifyListeners();
  }

  // دوال الأدمن
  void addProduct(ProductModel product) {
    _products.insert(0, product);
    notifyListeners();

    _firestore
        .collection('products')
        .doc(product.id)
        .set(product.toJson())
        .catchError((e) {
      debugPrint('Failed to add product to Firestore: $e');
    });
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();

    _firestore.collection('products').doc(id).delete().catchError((e) {
      debugPrint('Failed to delete product from Firestore: $e');
    });
  }
}