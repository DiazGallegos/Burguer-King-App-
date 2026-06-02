import 'package:flutter/material.dart';
import 'package:burgerking/shared/models/product_model.dart';
import 'package:burgerking/shared/models/cart_item_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  static const double _taxRate = 0.16;

  // ── Getters ────────────────────────────────────────────────────────
  List<CartItemModel> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => _items.isEmpty;

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * _taxRate;

  double get total => subtotal + tax;

  // ── Add to Cart ────────────────────────────────────────────────────
  void addProduct(ProductModel product, {int quantity = 1}) {
    final index =
        _items.indexWhere((item) => item.productId == product.id);

    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + quantity,
      );
    } else {
      _items.add(CartItemModel(
        productId: product.id,
        productName: product.name,
        productPrice: product.price,
        productImageUrl: product.imageUrl,
        quantity: quantity,
      ));
    }
    notifyListeners();
  }

  // ── Remove from Cart ──────────────────────────────────────────────
  void removeProduct(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  // ── Update Quantity ────────────────────────────────────────────────
  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeProduct(productId);
      return;
    }

    final index =
        _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  // ── Increment ──────────────────────────────────────────────────────
  void increment(String productId) {
    final index =
        _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      notifyListeners();
    }
  }

  // ── Decrement ──────────────────────────────────────────────────────
  void decrement(String productId) {
    final index =
        _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity - 1,
        );
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // ── Clear Cart ─────────────────────────────────────────────────────
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // ── Check if product is in cart ────────────────────────────────────
  bool containsProduct(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  int getProductQuantity(String productId) {
    final index =
        _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) return _items[index].quantity;
    return 0;
  }
}
