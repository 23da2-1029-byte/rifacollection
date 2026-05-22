import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    final routes = [
      AppRoutes.home,
      AppRoutes.productListing,
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.profile,
    ];
    if (index != 4) Navigator.pushNamed(context, routes[index]);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: StreamBuilder<List<OrderModel>>(
                stream: FirestoreService().getUserOrders(userId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryColor),
                    );
                  }
                  final orders = snapshot.data ?? [];
                  if (orders.isEmpty) {
                    return _buildEmpty();
                  }
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                    child: Column(
                      children: [
                        ...orders.map((order) => Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: _buildOrderCard(order),
                            )),
                        _buildViewPastCollections(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        onTabSelected: (i) => _onNavTap(context, i),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back,
                color: AppColors.primaryColor, size: 24),
          ),
          const Expanded(
            child: Text(
              'My Orders',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
                color: Color(0xFF3B2A2A),
              ),
            ),
          ),
          Consumer<CartProvider>(
            builder: (context, cart, _) => GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_bag_outlined,
                      color: AppColors.primaryColor, size: 26),
                  if (cart.items.isNotEmpty)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${cart.items.length}',
                            style: const TextStyle(
                              fontSize: 8,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final isCancelled = order.status == 'Cancelled';
    final firstItem = order.items.isNotEmpty ? order.items[0] : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A3B2A2A),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ORDER ${order.orderId}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: Color(0xFF524340),
                ),
              ),
              Text(
                _formatDate(order.date),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF84736F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Opacity(
            opacity: isCancelled ? 0.7 : 1.0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (firstItem != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 96,
                      height: 120,
                      child: firstItem.imageUrl.isNotEmpty
                          ? (isCancelled
                              ? ColorFiltered(
                                  colorFilter: const ColorFilter.matrix([
                                    0.2126, 0.7152, 0.0722, 0, 0,
                                    0.2126, 0.7152, 0.0722, 0, 0,
                                    0.2126, 0.7152, 0.0722, 0, 0,
                                    0,      0,      0,      1, 0,
                                  ]),
                                  child: Image.network(
                                    firstItem.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, _) =>
                                        Container(
                                            color: const Color(0xFFF6F3EE)),
                                  ),
                                )
                              : Image.network(
                                  firstItem.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, _) =>
                                      Container(
                                          color: const Color(0xFFF6F3EE)),
                                ))
                          : Container(color: const Color(0xFFF6F3EE)),
                    ),
                  ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (firstItem != null) ...[
                        Text(
                          firstItem.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1C1C19),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Size: ${firstItem.size}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF84736F),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${order.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF865043),
                            ),
                          ),
                          _buildStatusBadge(order.status),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case 'Delivered':
        bg = const Color(0xFFA8B5A0);
        fg = const Color(0xFF141E10);
        break;
      case 'Processing':
        bg = const Color(0xFFF0DDBF);
        fg = const Color(0xFF6F6149);
        break;
      case 'Cancelled':
        bg = const Color(0xFFFFDAD6);
        fg = const Color(0xFFBA1A1A);
        break;
      default:
        bg = const Color(0xFFE5E2DD);
        fg = const Color(0xFF524340);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildViewPastCollections() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'VIEW PAST COLLECTIONS',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF865043),
            decoration: TextDecoration.underline,
            decorationColor: Color(0xFF865043),
            decorationThickness: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: Color(0xFFD7C2BD)),
          SizedBox(height: 16),
          Text(
            'No orders yet',
            style: TextStyle(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              color: Color(0xFF84736F),
            ),
          ),
        ],
      ),
    );
  }
}
