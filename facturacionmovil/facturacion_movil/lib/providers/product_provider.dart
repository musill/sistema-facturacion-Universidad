import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../utils/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<ProductModel> _products = [];

  List<ProductModel> get products => _products;

  Future<void> fetchProducts(int categoryId) async {
    try {
      final response = await _apiService.fetchProducts(categoryId);
      _products = response.map<ProductModel>((json) => ProductModel.fromJson(json)).toList();
      notifyListeners();
    } catch (error) {
      print('Error al cargar productos: $error');
    }
  }
}
