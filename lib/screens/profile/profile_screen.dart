import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                child: Consumer<UserProvider>(
                  builder: (context, userProvider, _) {
                    final user = userProvider.user;
                    return Column(
                      children: [
                        const SizedBox(height: 24),
                        _buildProfileHeader(
                            context, user.fullName, user.email),
                        const SizedBox(height: 32),
                        _buildMenuList(context),
                        _buildLogoutButton(context),
                      ],
                    );
                  },
                ),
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
          const Icon(Icons.menu, color: AppColors.primaryColor, size: 26),
          const Expanded(
            child: Text(
              'RIFA COLLECTION',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                letterSpacing: 4.0,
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

  Widget _buildProfileHeader(
      BuildContext context, String name, String email) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFFC9897A),
                    Color(0xFFF0DDBF),
                  ],
                ),
              ),
              child: ClipOval(
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuC_0vLHg2tbHM_GZ1-9nbwRYG84lZl8A2Y2yQcavwzc-CNejWL7npt30ZCixMPKakJr0r8vkJnX0DiibPm_KVcgCws9nc8atxKJ2hCWC_NcerrmLoaaHR2zQyHPktMUDE1KbfFIgV0Okbcs434RFjPT3Pwi8MnjVr8d2VF6nMmWjTFWrpx3V6Onm_XtaA9UBwksj1axhcdvdXfogPmQgKZqaVNQ0Z06isvQDmdKWclyVoooNolt1BfSPGwcoSz44AbvuVTPdgQfRm0',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, _) => Container(
                    color: const Color(0xFFF0DDBF),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF865043),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFF865043),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1A3B2A2A),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          name.isNotEmpty ? name : 'Guest',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1C1C19),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF84736F),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.editProfile),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFD7C2BD), width: 1),
            foregroundColor: const Color(0xFF865043),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          child: const Text(
            'Edit Profile',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuList(BuildContext context) {
    final items = [
      _MenuItem(
        icon: Icons.inventory_2_outlined,
        label: 'My Orders',
        onTap: () => Navigator.pushNamed(context, AppRoutes.orderHistory),
      ),
      _MenuItem(
        icon: Icons.favorite_border,
        label: 'My Wishlist',
        onTap: () => Navigator.pushNamed(context, AppRoutes.wishlist),
      ),
      _MenuItem(
        icon: Icons.location_on_outlined,
        label: 'Delivery Addresses',
        onTap: () {},
      ),
      _MenuItem(
        icon: Icons.payments_outlined,
        label: 'Payment Methods',
        onTap: () {},
      ),
      _MenuItem(
        icon: Icons.notifications_outlined,
        label: 'Notifications',
        onTap: () {},
      ),
      _MenuItem(
        icon: Icons.help_outline,
        label: 'Help & Support',
        onTap: () {},
      ),
      _MenuItem(
        icon: Icons.info_outline,
        label: 'About App',
        onTap: () {},
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: items.map((item) {
          final isLast = item == items.last;
          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(item.icon,
                          color: const Color(0xFF84736F), size: 24),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1C1C19),
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          color: Color(0xFFD7C2BD), size: 22),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  thickness: 1,
                  color: const Color(0xFFD7C2BD).withValues(alpha: 0.3),
                  indent: 56,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: GestureDetector(
        onTap: () async {
          Provider.of<CartProvider>(context, listen: false).clearUserId();
          Provider.of<WishlistProvider>(context, listen: false).clearUserId();
          await AuthService().signOut();
          if (context.mounted) {
            Navigator.pushReplacementNamed(context, AppRoutes.auth);
          }
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Color(0xFFC9897A), size: 22),
            SizedBox(width: 12),
            Text(
              'Logout',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: Color(0xFFC9897A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem(
      {required this.icon, required this.label, required this.onTap});
}
