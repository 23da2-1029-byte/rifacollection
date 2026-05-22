import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../services/firestore_service.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  List<OrderModel> get orders => _orders;

  void placeOrder(
    List<CartItemModel> items,
    double totalAmount,
    String deliveryAddress,
  ) {
    final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
    final order = OrderModel(
      orderId: orderId,
      items: items,
      totalAmount: totalAmount,
      status: 'Processing',
      date: DateTime.now(),
      deliveryAddress: deliveryAddress,
    );
    _orders.add(order);
    notifyListeners();

    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isNotEmpty) {
      FirestoreService().placeOrder(userId, order);
    }
  }

  List<OrderModel> getOrders() => _orders;
}
