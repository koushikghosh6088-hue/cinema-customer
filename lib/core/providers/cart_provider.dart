import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/food_item.dart';

class CartItem {
  final FoodItem foodItem;
  final int quantity;
  final String? note;

  CartItem({required this.foodItem, required this.quantity, this.note});

  CartItem copyWith({int? quantity, String? note}) {
    return CartItem(
      foodItem: foodItem,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(FoodItem item) {
    print('CartNotifier: Adding item ${item.name}');
    final existingIndex =
        state.indexWhere((element) => element.foodItem.id == item.id);
    if (existingIndex != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            state[i].copyWith(quantity: state[i].quantity + 1)
          else
            state[i]
      ];
    } else {
      state = [...state, CartItem(foodItem: item, quantity: 1, note: null)];
    }
    print('CartNotifier: New state length ${state.length}');
  }

  void removeItem(String itemId) {
    state = state.where((element) => element.foodItem.id != itemId).toList();
  }

  void updateQuantity(String itemId, int delta) {
    state = [
      for (final item in state)
        if (item.foodItem.id == itemId)
          item.copyWith(quantity: (item.quantity + delta).clamp(1, 99))
        else
          item
    ];
  }

  void updateItemNote(String itemId, String? note) {
    state = [
      for (final item in state)
        if (item.foodItem.id == itemId) item.copyWith(note: note) else item
    ];
  }

  double get totalAmount {
    return state.fold(
        0, (sum, item) => sum + (item.foodItem.price * item.quantity));
  }

  void clearCart() {
    state = [];
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});
