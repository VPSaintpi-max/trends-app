import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(Product product) {
    final exists = state.any((i) => i.product.id == product.id);
    if (exists) return;
    state = [...state, CartItem(id: product.id, product: product, quantity: 1)];
  }

  void removeItem(String productId) {
    state = state.where((i) => i.product.id != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    state = state
        .map((i) => i.product.id == productId
            ? CartItem(id: i.id, product: i.product, quantity: quantity)
            : i)
        .toList();
  }

  void clear() => state = [];

  double get subtotal =>
      state.fold(0, (sum, item) => sum + item.total);
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>(
  (_) => CartNotifier(),
);
