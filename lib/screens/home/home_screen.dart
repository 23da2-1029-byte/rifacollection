import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../providers/app_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common/product_card.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ProductModel> _getFiltered(
      String category, List<ProductModel> products) {
    if (category == 'All') return products;
    return products.where((p) => p.category == category).toList();
  }

  void _onNavTap(int index) {
    final routes = [
      AppRoutes.home,
      AppRoutes.productListing,
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.profile,
    ];
    if (index != 0) Navigator.pushNamed(context, routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProductModel>>(
      stream: FirestoreService().getProducts(),
      builder: (context, productSnapshot) {
        final allProducts = productSnapshot.data ?? [];

        return Consumer<AppProvider>(
          builder: (context, appProvider, _) {
            final filtered =
                _getFiltered(appProvider.selectedCategory, allProducts);
            final featured = filtered.take(4).toList();

            return Scaffold(
              backgroundColor: AppColors.backgroundColor,
              body: CustomScrollView(
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSearchBar(),
                          const SizedBox(height: 24),
                          _buildHeroBanner(),
                          const SizedBox(height: 28),
                          _buildCategoriesSection(appProvider),
                          const SizedBox(height: 28),
                          _buildFeaturedSection(featured),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: BottomNavBar(onTabSelected: _onNavTap),
            );
          },
        );
      },
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.backgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            Icon(Icons.menu, color: AppColors.primaryColor, size: 26),
            const SizedBox(width: 12),
            const Text(
              'RIFA COLLECTION',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF3B2A2A),
                letterSpacing: 2.0,
              ),
            ),
            const Spacer(),
            Icon(Icons.notifications_outlined,
                color: AppColors.primaryColor, size: 26),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
              child: Icon(Icons.shopping_bag_outlined,
                  color: AppColors.primaryColor, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.search),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E2DD),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.search, color: Color(0xFF84736F), size: 20),
            const SizedBox(width: 10),
            Text(
              'Search products…',
              style: TextStyle(
                fontSize: 13,
                color: const Color(0xFF84736F).withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAVE_mlN471MN3rzSpcXsVBPjEN1NMc5i77EYAkHKESzBkXUl8ogesiGhdHlplmUHG2PHyP5U_a5JaRfcC3xbbp6ob3b7G1qX0TuB8N1vaGA5oqZxGKVfJp5xN84s-apJUEgyiTGiZbFltIJFbHUKULiZoiJ6nEaDrzKo9_L6mRSzOxTeej7awQHvSZ0-NRrDgd3YrTaMCJYWSPrd_COOw2c7jAVPZmVz3Mv5JwyqD5nHHR6mt26SK3u71SxwI15EOYm3faDCsv98U',
              fit: BoxFit.cover,
              errorBuilder: (context, error, _) => Container(
                color: AppColors.secondaryColor,
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x333B2A2A),
                    Color(0xCC3B2A2A),
                  ],
                  stops: [0.0, 0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'New Arrivals',
                    style: TextStyle(
                      fontSize: 34,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Shop the latest looks',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.productListing),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'EXPLORE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(AppProvider appProvider) {
    final chips = [
      {'label': 'All', 'type': 'all'},
      {'label': 'Women', 'type': 'secondary'},
      {'label': 'Men', 'type': 'secondary'},
      {'label': 'Kids', 'type': 'secondary'},
      {'label': 'Accessories', 'type': 'secondary'},
      {'label': 'Sale', 'type': 'tertiary'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C19),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.productListing),
              child: const Text(
                'See all',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF865043),
                  decoration: TextDecoration.underline,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: chips.map((chip) {
              final label = chip['label']!;
              final type = chip['type']!;
              final isSelected = appProvider.selectedCategory == label;

              Color bgColor;
              Color textColor;

              if (type == 'all') {
                bgColor = const Color(0xFFC9897A);
                textColor = const Color(0xFF50241A);
              } else if (type == 'tertiary') {
                bgColor = const Color(0xFF909D89);
                textColor = const Color(0xFF293425);
              } else {
                bgColor = isSelected
                    ? const Color(0xFFC9897A)
                    : const Color(0xFFF0DDDB);
                textColor = isSelected
                    ? const Color(0xFF50241A)
                    : const Color(0xFF6F6149);
              }

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => appProvider.setCategory(label),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedSection(List<ProductModel> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Featured Products',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C19),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.productListing),
              child: const Text(
                'See all',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF865043),
                  decoration: TextDecoration.underline,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.62,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) =>
              ProductCard(product: products[index]),
        ),
      ],
    );
  }
}
