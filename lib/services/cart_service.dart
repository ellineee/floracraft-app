
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CartService {
  static const String cartKey = 'floracraft_cart';

  static Future<List<Map<String, dynamic>>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getString(cartKey);

    if (cartData == null) return [];

    final List decoded = jsonDecode(cartData);

    return decoded
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> _saveCart(
    List<Map<String, dynamic>> cart,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cartKey, jsonEncode(cart));
  }

  static Future<void> addProduct({
    required int id,
    required String name,
    required double price,
    required int stock,
    String? image,
  }) async {
    final cart = await getCart();

    final index = cart.indexWhere(
      (item) => item['id'] == id,
    );

    if (index != -1) {
      final currentQuantity = cart[index]['quantity'] as int;

      if (currentQuantity < stock) {
        cart[index]['quantity'] = currentQuantity + 1;
      }
    } else {
      if (stock > 0) {
        cart.add({
          'id': id,
          'name': name,
          'price': price,
          'stock': stock,
          'image': image,
          'quantity': 1,
        });
      }
    }

    await _saveCart(cart);
  }

  static Future<void> updateQuantity(
    int id,
    int quantity,
  ) async {
    final cart = await getCart();

    final index = cart.indexWhere(
      (item) => item['id'] == id,
    );

    if (index == -1) return;

    final stock = cart[index]['stock'] as int;

    if (quantity <= 0) {
      cart.removeAt(index);
    } else if (quantity <= stock) {
      cart[index]['quantity'] = quantity;
    }

    await _saveCart(cart);
  }

  static Future<void> removeProduct(int id) async {
    final cart = await getCart();

    cart.removeWhere(
      (item) => item['id'] == id,
    );

    await _saveCart(cart);
  }

  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cartKey);
  }

  static double calculateTotal(
    List<Map<String, dynamic>> cart,
  ) {
    double total = 0;

    for (final item in cart) {
      total +=
          (item['price'] as num).toDouble() *
          (item['quantity'] as int);
    }

    return total;
  }
}
