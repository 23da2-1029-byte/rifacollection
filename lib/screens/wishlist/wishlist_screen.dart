import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  void _onNavTap(int index) {
    final routes = [
      AppRoutes.home,
      AppRoutes.productListing,
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.profile,
    ];
    if (index != 2) Navigator.pushNamed(context, routes[index]);
  }

  void _addToCart(BuildContext context, ProductModel product) {
    Provider.of<CartProvider>(context, listen: false).addItem(
      CartItemModel(
        productId: product.id,
        name: product.name,
        price: product.isSale && product.salePrice != null
            ? product.salePrice!
            : product.price,
        imageUrl: product.imageUrl,
        size: product.sizes.isNotEmpty ? product.sizes[0] : 'M',
        quantity: 1,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: StreamBuilder<List<ProductModel>>(
          stream: FirestoreService().getProducts(),
          builder: (context, productSnapshot) {
            final allProducts = productSnapshot.data ?? [];

            return Consumer<WishlistProvider>(
              builder: (context, wishlist, _) {
                final items = allProducts
                    .where((p) => wishlist.wishlistIds.contains(p.id))
                    .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding:
                            const EdgeInsets.fromLTRB(24, 0, 24, 100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Text(
                                '${items.length} PIECES SAVED',
                                style: const TextStyle(
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                  color: Color(0xFF524340),
                                ),
                              ),
                            ),
                            if (items.isEmpty)
                              _buildEmpty()
                            else ...[
                              GridView.builder(
                                shrinkWrap: true,
                                physics:
                                    const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 32,
                                  childAspectRatio: 0.56,
                                ),
                                itemCount: items.length,
                                itemBuilder: (context, i) =>
                                    _buildWishlistCard(
                                        context, wishlist, items[i]),
                              ),
                              const SizedBox(height: 40),
                              _buildEditorialSection(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavBar(onTabSelected: _onNavTap),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          const Icon(Icons.menu, color: AppColors.primaryColor, size: 26),
          const Spacer(),
          const Text(
            'My Wishlist',
            style: TextStyle(
              fontSize: 26,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              color: Color(0xFF3B2A2A),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined,
                    color: AppColors.primaryColor, size: 26),
                Positioned(
                  top: -4,
                  right: -4,
                  child: Consumer<CartProvider>(
                    builder: (context, cart, _) => cart.items.isEmpty
                        ? const SizedBox.shrink()
                        : Container(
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistCard(
      BuildContext context, WishlistProvider wishlist, ProductModel product) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.productDetail,
        arguments: product.id,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFF6F3EE),
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, _) =>
                                Container(color: AppColors.secondaryColor),
                          )
                        : Container(color: AppColors.secondaryColor),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () => wishlist.toggle(product.id),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.82),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: Color(0xFFBA1A1A),
                        size: 17,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1C1C19),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: Color(0xFF524340),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: OutlinedButton(
              onPressed: () => _addToCart(context, product),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                    color: Color(0xFFC9897A), width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'ADD TO CART',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Color(0xFFC9897A),
                ),
              ),
            ),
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
          SizedBox(height: 60),
          Icon(Icons.favorite_border, size: 64, color: Color(0xFFD7C2BD)),
          SizedBox(height: 16),
          Text(
            'Your wishlist is empty',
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

  Widget _buildEditorialSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F3EE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Complete Your Look',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              color: Color(0xFF865043),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Discover pieces curated specifically for your saved selection.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF524340),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.productListing),
            child: const Text(
              'Explore Collection',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF865043),
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFFC9897A),
                decorationThickness: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
