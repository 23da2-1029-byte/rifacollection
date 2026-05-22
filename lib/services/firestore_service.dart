import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Products ──────────────────────────────────────────────────────────────

  Stream<List<ProductModel>> getProducts() {
    return _db.collection('products').snapshots().map((snap) =>
        snap.docs.map((doc) {
          // Create a mutable copy — doc.data() on QueryDocumentSnapshot
          // returns a non-null but potentially unmodifiable map.
          final data = Map<String, dynamic>.from(doc.data());
          data['id'] = doc.id;
          return ProductModel.fromMap(data);
        }).toList());
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists) return null;
    // doc.data() on DocumentSnapshot is nullable — guard before using.
    final raw = doc.data();
    if (raw == null) return null;
    final data = Map<String, dynamic>.from(raw);
    data['id'] = doc.id;
    return ProductModel.fromMap(data);
  }

  // ── Cart ──────────────────────────────────────────────────────────────────

  String _cartItemId(String productId, String size) =>
      '${productId}_$size'.replaceAll('/', '_');

  Future<void> addToCart(String userId, CartItemModel item) async {
    final docId = _cartItemId(item.productId, item.size);
    final ref = _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(docId);

    final existing = await ref.get();
    if (existing.exists) {
      final currentQty = (existing.data()?['quantity'] as int?) ?? 0;
      await ref.update({'quantity': currentQty + item.quantity});
    } else {
      await ref.set(item.toMap());
    }
  }

  Future<void> removeFromCart(
      String userId, String productId, String size) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(_cartItemId(productId, size))
        .delete();
  }

  Future<void> updateCartQuantity(
      String userId, String productId, String size, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(userId, productId, size);
      return;
    }
    await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(_cartItemId(productId, size))
        .update({'quantity': quantity});
  }

  Future<List<CartItemModel>> getCartItemsOnce(String userId) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();
    return snap.docs
        .map((doc) => CartItemModel.fromMap(doc.data()))
        .toList();
  }

  Future<void> clearCart(String userId) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Orders ────────────────────────────────────────────────────────────────

  Future<void> placeOrder(String userId, OrderModel order) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('orders')
        .doc(order.orderId)
        .set(order.toMap());
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    if (userId.isEmpty) return const Stream.empty();
    return _db
        .collection('users')
        .doc(userId)
        .collection('orders')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => OrderModel.fromMap(doc.data())).toList());
  }

  // ── Wishlist ──────────────────────────────────────────────────────────────

  Stream<List<String>> getWishlist(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.id).toList());
  }

  Future<void> addToWishlist(String userId, String productId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(productId)
        .set({'addedAt': FieldValue.serverTimestamp()});
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(productId)
        .delete();
  }

  // ── Profile ───────────────────────────────────────────────────────────────

  Future<void> saveUserProfile(String userId, UserModel user) async {
    await _db.collection('users').doc(userId).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    // doc.data() on DocumentSnapshot is nullable — guard before using.
    final data = doc.data();
    if (data == null) return null;
    return UserModel.fromMap(data);
  }
}
