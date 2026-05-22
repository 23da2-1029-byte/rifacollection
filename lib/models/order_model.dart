import 'cart_item_model.dart';

class OrderModel {
  final String orderId;
  final List<CartItemModel> items;
  final double totalAmount;
  final String status; // Delivered, Processing, Cancelled
  final DateTime date;
  final String deliveryAddress;

  OrderModel({
    required this.orderId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.date,
    required this.deliveryAddress,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    // Parse items list safely
    final rawItems = map['items'];
    final items = rawItems is List
        ? rawItems.map((item) {
            final i = item as Map<String, dynamic>;
            return CartItemModel(
              productId: (i['productId'] as String?) ?? '',
              name: (i['name'] as String?) ?? '',
              price: (i['price'] as num?)?.toDouble() ?? 0.0,
              imageUrl: (i['imageUrl'] as String?) ?? '',
              size: (i['size'] as String?) ?? '',
              quantity: (i['quantity'] as int?) ?? 1,
            );
          }).toList()
        : <CartItemModel>[];

    // Parse date safely
    DateTime date;
    try {
      final rawDate = map['date'];
      date = rawDate is String
          ? DateTime.parse(rawDate)
          : DateTime.now();
    } catch (_) {
      date = DateTime.now();
    }

    return OrderModel(
      orderId: (map['orderId'] as String?) ?? '',
      items: items,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: (map['status'] as String?) ?? 'Processing',
      date: date,
      deliveryAddress: (map['deliveryAddress'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'items': items
          .map((item) => {
                'productId': item.productId,
                'name': item.name,
                'price': item.price,
                'imageUrl': item.imageUrl,
                'size': item.size,
                'quantity': item.quantity,
              })
          .toList(),
      'totalAmount': totalAmount,
      'status': status,
      'date': date.toIso8601String(),
      'deliveryAddress': deliveryAddress,
    };
  }
}
