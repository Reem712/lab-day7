import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ProductProvider with ChangeNotifier {
  final Dio _dio = Dio();

  List<String> _categories = ['All Products'];
  List<dynamic> _products = [];
  String _selectedCategory = 'All Products';
  bool isLoadingCategories = false;
  bool isLoadingProducts = false;

  List<String> get categories => [..._categories];
  List<dynamic> get products => [..._products];
  String get selectedCategory => _selectedCategory;

  // ─── FETCH CATEGORIES ────────────────────────────────────
  Future<void> fetchCategories() async {
    if (_categories.length > 1) return; // already fetched
    isLoadingCategories = true;
    notifyListeners();

    try {
      final response =
          await _dio.get('https://dummyjson.com/products/categories');
      if (response.statusCode == 200) {
        final fetched = List<String>.from(
          response.data.map((c) => c['name'].toString()),
        );
        _categories = ['All Products', ...fetched];
      }
    } catch (_) {}

    isLoadingCategories = false;
    notifyListeners();
  }

  // ─── SELECT CATEGORY ─────────────────────────────────────
  Future<void> selectCategory(String category) async {
    _selectedCategory = category;
    notifyListeners();
    await fetchProducts(category);
  }

  // ─── FETCH PRODUCTS ──────────────────────────────────────
  Future<void> fetchProducts(String category) async {
    isLoadingProducts = true;
    notifyListeners();

    try {
      final url = category == 'All Products'
          ? 'https://dummyjson.com/products'
          : 'https://dummyjson.com/products/category/${category.toLowerCase()}';

      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        _products = response.data['products'];
      }
    } catch (_) {}

    isLoadingProducts = false;
    notifyListeners();
  }
}
