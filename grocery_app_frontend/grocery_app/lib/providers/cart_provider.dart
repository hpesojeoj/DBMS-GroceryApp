// lib/providers/cart_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  Map<String, CartItem> _items = {};
  final String? authToken;
  final String? userId;
  final String _apiUrl = 'http://localhost:5000/api/cart';

  CartProvider(this.authToken, this.userId);

  Map<String, CartItem> get items {
    return {..._items};
  }

  int get itemCount {
    return _items.length;
  }

  Future<void> fetchCart() async {
    if (userId == null) return;
    try {
      final response = await http.get(Uri.parse('$_apiUrl/$userId'));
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
      await http.post(
        Uri.parse('$_apiUrl/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'productId': productId,
          'quantity': 1,
        }),
      );
      await fetchCart(); // Refetch to get the updated cart state
    } catch (error) {
      rethrow;
    }
  }

  Future<void> removeItem(String productId) async {
    try {
      await http.post(
        Uri.parse('$_apiUrl/remove'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId, 'productId': productId}),
      );
      _items.remove(productId);
      notifyListeners();
    } catch (error) {
      rethrow;
    }
  }
}
