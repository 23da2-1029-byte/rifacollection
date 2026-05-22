import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../services/firestore_service.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  String? _userId;
  StreamSubscription<User?>? _authSub;

  CartProvider() {
    // Auto-initialize from Firebase auth on every cold start
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        setUserId(user.uid);
      } else {
        clearUserId();
      }
    });
  }

  List<CartItemModel> get items => _items;

  int get totalItems {
    int count = 0;
    for (var item in _items) {
      count += item.quantity;
    }
    return count;
  }

  double get totalPrice {
    double total = 0;
    for (var item in _items) {
      total += item.totalPrice;
    }
    return total;
  }

  void setUserId(String userId) {
    if (_userId == userId) return; // already set — skip duplicate calls
    _userId = userId;
    _loadFromFirestore();
  }

  void clearUserId() {
    _userId = null;
    _items.clear();
    notifyListeners();
  }

  Future<void> _loadFromFirestore() async {
    if (_userId == null) return;
    try {
      final firestoreItems =
          await FirestoreService().getCartItemsOnce(_userId!);
      _items.clear();
      _items.addAll(firestoreItems);
      notifyListeners();
    } catch (_) {}
  }

  void addItem(CartItemModel item) {
    final existingIndex = _items.indexWhere(
      (e) => e.productId == item.productId && e.size == item.size,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();

    if (_userId != null) {
      FirestoreService().addToCart(_userId!, item);
    }
  }

  void removeItem(String productId, String size) {
    _items.removeWhere(
        (item) => item.productId == productId && item.size == size);
    notifyListeners();

    if (_userId != null) {
      FirestoreService().removeFromCart(_userId!, productId, size);
    }
  }

  void updateQuantity(String productId, String size, int quantity) {
    final index = _items.indexWhere(
      (e) => e.productId == productId && e.size == size,
    );

    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(productId, size);
      } else {
        _items[index].quantity = quantity;
        notifyListeners();
        if (_userId != null) {
          FirestoreService()
              .updateCartQuantity(_userId!, productId, size, quantity);
        }
      }
    }
  }

  void clearCart() {
    final userId = _userId;
    _items.clear();
    notifyListeners();

    if (userId != null) {
      FirestoreService().clearCart(userId);
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
