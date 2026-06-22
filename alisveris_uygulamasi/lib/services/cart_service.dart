import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();

  factory CartService() => _instance;

  CartService._internal();

  List<Product> items = [];

  void addToCart(Product product) {
    if (!items.any((p) => p.id == product.id)) {
      items.add(product);
      notifyListeners();
    }
  }

  void removeFromCart(int productId) {
    items.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  Future<void> clearCart() async {
    items.clear();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('cartItems');
    notifyListeners();
  }

  double get totalPrice => items.fold(0, (sum, item) => sum + item.price);

  bool hasMultipleSellers() {
    if (items.isEmpty) return false;
    int firstSellerId = items.first.userId;
    return items.any((item) => item.userId != firstSellerId);
  }
}