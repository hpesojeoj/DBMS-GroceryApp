// lib/providers/cart_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/cart_item.dart';
import '../models/product.dart';
import '../server_config.dart';

class CartProvider with ChangeNotifier {
  Map<String, CartItem> _items = {};
  final String? authToken;
  final String? userId;
  // Called when the server rejects the login
  final VoidCallback? onUnauthorized;
  String get _apiUrl => '${ServerConfig.baseUrl}/api/cart';

  CartProvider(this.authToken, this.userId, this.onUnauthorized);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $authToken',
  };

  Map<String, CartItem> get items {
    return {..._items};
  }

  int get itemCount {
    return _items.length;
  }

  Future<void> fetchCart() async {
    if (userId == null) return;
    try {
      final response = await http.get(Uri.parse(_apiUrl), headers: _headers);
      if (response.statusCode == 401) {
        onUnauthorized?.call();
        return;
      }
      final extractedData = json.decode(response.body) as Map<String, dynamic>;
      final Map<String, CartItem> loadedItems = {};

      if (extractedData['items'] != null) {
        List<dynamic> cartItems = extractedData['items'];
        for (var itemData in cartItems) {
          final productData = itemData['productId'];
          loadedItems[productData['_id']] = CartItem(
            id: DateTime.now().toString(), // You might want a better ID system
            product: Product.fromJson(productData),
            quantity: itemData['quantity'],
          );
        }
      }
      _items = loadedItems;
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }

  Future<void> addItem(String productId) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/add'),
        headers: _headers,
        body: json.encode({'productId': productId, 'quantity': 1}),
      );
      if (response.statusCode == 401) {
        onUnauthorized?.call();
        return;
      }
      await fetchCart(); // Refetch to get the updated cart state
    } catch (error) {
      rethrow;
    }
  }

  Future<void> removeItem(String productId) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/remove'),
        headers: _headers,
        body: json.encode({'productId': productId}),
      );
      if (response.statusCode == 401) {
        onUnauthorized?.call();
        return;
      }
      _items.remove(productId);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }
}
