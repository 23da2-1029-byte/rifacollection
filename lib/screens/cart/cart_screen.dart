import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    final routes = [
      AppRoutes.home,
      AppRoutes.productListing,
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.profile,
    ];
    if (index != 3) Navigator.pushNamed(context, routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Consumer<CartProvider>(
          builder: (context, cart, _) {
            return Stack(
              children: [
                Column(
                  children: [
                    _buildTopBar(context),
                    Expanded(
                      child: cart.items.isEmpty
                          ? _buildEmpty()
                          : _buildContent(context, cart),
                    ),
                  ],
                ),
                if (cart.items.isNotEmpty)
                  Positioned(
                    bottom: kBottomNavigationBarHeight + 12,
                    left: 24,
                    right: 24,
                    child: _buildCheckoutButton(context),
                  ),
              ],
            );
          },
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
          const Icon(Icons.menu, color: AppColors.primaryColor, size: 26),
          const Spacer(),
          const Text(
            'MY CART',
            style: TextStyle(
              fontSize: 24,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              color: Color(0xFF3B2A2A),
              letterSpacing: 2.5,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {},
            child: const Icon(Icons.shopping_bag_outlined,
                color: AppColors.primaryColor, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 64, color: Color(0xFFD7C2BD)),
          SizedBox(height: 16),
          Text(
            'Your cart is empty',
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

  Widget _buildContent(BuildContext context, CartProvider cart) {
    const deliveryFee = 12.0;
    final total = cart.totalPrice + deliveryFee;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Items list
          ...List.generate(cart.items.length, (i) {
            final item = cart.items[i];
            return Column(
              children: [
                _buildCartItem(context, cart, item),
                if (i < cart.items.length - 1)
                  Divider(
                    color: const Color(0xFFD7C2BD).withValues(alpha: 0.3),
                    height: 32,
                    thickness: 1,
                  ),
              ],
            );
          }),

          const SizedBox(height: 36),

          // Order Summary Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: const Color(0xFFD7C2BD).withValues(alpha: 0.2)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x063B2A2A),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1C1C19),
                  ),
                ),
                const SizedBox(height: 16),
                _summaryRow('Subtotal',
                    '\$${cart.totalPrice.toStringAsFixed(2)}'),
                const SizedBox(height: 12),
                _summaryRow('Delivery Fee',
                    '\$${deliveryFee.toStringAsFixed(2)}'),
                const SizedBox(height: 12),
                Divider(
                  color: const Color(0xFFD7C2BD).withValues(alpha: 0.3),
                  thickness: 1,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1C1C19),
                      ),
                    ),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC9897A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(
      BuildContext context, CartProvider cart, dynamic item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Thumbnail
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 80,
            height: 80,
            child: Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, _) =>
                  Container(color: AppColors.secondaryColor),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1C1C19),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'SIZE: ${item.size.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: Color(0xFF84736F),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '\$${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF865043),
                    ),
                  ),
                  const Spacer(),
                  // Quantity pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F3EE),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => cart.updateQuantity(
                              item.productId, item.size, item.quantity - 1),
                          child: const Icon(Icons.remove,
                              size: 15, color: Color(0xFF524340)),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1C1C19),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => cart.updateQuantity(
                              item.productId, item.size, item.quantity + 1),
                          child: const Icon(Icons.add,
                              size: 15, color: Color(0xFF524340)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Delete
        GestureDetector(
          onTap: () => cart.removeItem(item.productId, item.size),
          child: const Icon(Icons.delete_outline,
              size: 22, color: Color(0xFF84736F)),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF84736F))),
        Text(value,
            style: const TextStyle(fontSize: 14, color: Color(0xFF84736F))),
      ],
    );
  }

  Widget _buildCheckoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.checkout),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC9897A),
          foregroundColor: const Color(0xFF50241A),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: const Text(
          'PROCEED TO CHECKOUT',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
          ),
        ),
      ),
    );
  }
}
