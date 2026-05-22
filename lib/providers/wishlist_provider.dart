import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';

class WishlistProvider extends ChangeNotifier {
  final List<String> _wishlistIds = [];
  String? _userId;
  StreamSubscription<List<String>>? _wishlistSub;
  StreamSubscription<User?>? _authSub;

  WishlistProvider() {
    // Auto-initialize from Firebase auth on every cold start
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        setUserId(user.uid);
      } else {
        clearUserId();
      }
    });
  }

  List<String> get wishlistIds => List.unmodifiable(_wishlistIds);

  // Called after login / registration (or auto-called by auth listener)
  void setUserId(String userId) {
    if (_userId == userId) return; // already set — skip duplicate calls
    _userId = userId;
    _wishlistSub?.cancel();
    _wishlistSub =
        FirestoreService().getWishlist(userId).listen((ids) {
      _wishlistIds
        ..clear()
        ..addAll(ids);
      notifyListeners();
    });
  }

  // Called on logout (or auto-called by auth listener)
  void clearUserId() {
    _userId = null;
    _wishlistSub?.cancel();
    _wishlistSub = null;
    _wishlistIds.clear();
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void addToWishlist(String productId) {
    if (_wishlistIds.contains(productId)) return;
    _wishlistIds.add(productId);
    notifyListeners();
    if (_userId != null) {
      FirestoreService().addToWishlist(_userId!, productId);
    }
  }

  void removeFromWishlist(String productId) {
    _wishlistIds.remove(productId);
    notifyListeners();
    if (_userId != null) {
      FirestoreService().removeFromWishlist(_userId!, productId);
    }
  }

  void toggle(String productId) {
    if (isWishlisted(productId)) {
      removeFromWishlist(productId);
    } else {
      addToWishlist(productId);
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _wishlistSub?.cancel();
    super.dispose();
  }
}
