// lib/providers/product_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  String? authToken;
  // Called when the server rejects the login
  VoidCallback? onUnauthorized;
  // Remember to use 'localhost' for web and '10.0.2.2' for Android emulator
  final String _apiUrl = 'http://localhost:5000/api/products';

  List<Product> get products {
    return [..._products];
  }

  Future<void> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      final extractedData = json.decode(response.body) as List<dynamic>;
      if (extractedData.isEmpty) {
        return;
      }
      _products = extractedData
          .map((prodData) => Product.fromJson(prodData))
          .toList();
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  // --- NEW METHOD TO ADD A PRODUCT ---
  Future<void> addProduct(String name, String price, String imageUrl) async {
    final url = Uri.parse(_apiUrl); // POST to the base URL
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: json.encode({
          'name': name,
          'price': double.parse(price),
          'imageUrl': imageUrl,
        }),
      );

      if (response.statusCode == 201) {
        final newProduct = Product.fromJson(json.decode(response.body));
        _products.add(newProduct);
        notifyListeners();
      } else if (response.statusCode == 401) {
        onUnauthorized?.call();
        throw Exception('Please log in again');
      } else {
        throw Exception('Failed to add product');
      }
    } catch (error) {
      rethrow;
    }
  }
}
