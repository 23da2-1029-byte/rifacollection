import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/navigation/bottom_nav_bar.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  late String _category;
  String _subFilter = 'All Clothing';
  String _sortBy = 'Newest';

  final List<String> _subFilters = [
    'All Clothing',
    'Dresses',
    'Knitwear',
    'Outerwear',
    'Accessories',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as String?;
    _category = args ?? 'All';
  }

  List<ProductModel> _applyFilter(List<ProductModel> all) {
    return _category == 'All'
        ? all
        : all.where((p) => p.category == _category).toList();
  }

  void _onNavTap(int index) {
    final routes = [
      AppRoutes.home,
      AppRoutes.productListing,
      AppRoutes.wishlist,
      AppRoutes.cart,
      AppRoutes.profile,
    ];
    if (index != 1) Navigator.pushNamed(context, routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProductModel>>(
      stream: FirestoreService().getProducts(),
      builder: (context, snapshot) {
        final products = _applyFilter(snapshot.data ?? []);

        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildSubFilterBar(),
                _buildSortCountBar(products.length),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 28,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) =>
                        _buildProductCard(products[index]),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomNavBar(onTabSelected: _onNavTap),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back,
                color: AppColors.primaryColor, size: 24),
          ),
          Expanded(
            child: Text(
              _category.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
                color: Color(0xFF3B2A2A),
                letterSpacing: 2.0,
              ),
            ),
          ),
          GestureDetector(
            onTap: _showSortSheet,
            child: const Icon(Icons.tune,
                color: AppColors.primaryColor, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildSubFilterBar() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _subFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final label = _subFilters[i];
          final isActive = _subFilter == label;
          return GestureDetector(
            onTap: () => setState(() => _subFilter = label),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFC9897A)
                    : const Color(0xFFF6F3EE),
                borderRadius: BorderRadius.circular(999),
                border: isActive
                    ? null
                    : Border.all(
                        color: const Color(0xFFD7C2BD).withValues(alpha: 0.3),
                        width: 1,
                      ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF50241A)
                      : const Color(0xFF524340),
                  letterSpacing: 0.2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortCountBar(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0x1AD7C2BD), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing $count results'.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 0.5,
              color: Color(0xFF524340),
            ),
          ),
          GestureDetector(
            onTap: _showSortSheet,
            child: const Row(
              children: [
                Text(
                  'SORT BY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: Color(0xFF1C1C19),
                  ),
                ),
                SizedBox(width: 2),
                Icon(Icons.expand_more, size: 18, color: Color(0xFF1C1C19)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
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
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    color: Colors.white,
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, _) =>
                                Container(color: AppColors.secondaryColor),
                          )
                        : Container(
                            color: AppColors.secondaryColor,
                            child: const Center(
                              child: Icon(Icons.image_not_supported,
                                  color: AppColors.mocha),
                            ),
                          ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Consumer<WishlistProvider>(
                    builder: (context, wishlist, _) {
                      final wished = wishlist.isWishlisted(product.id);
                      return GestureDetector(
                        onTap: () => wishlist.toggle(product.id),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.82),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            wished ? Icons.favorite : Icons.favorite_border,
                            color: wished
                                ? AppColors.primaryColor
                                : const Color(0xFF524340),
                            size: 17,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (product.isNew)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF909D89),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'NEW IN',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: Color(0xFF293425),
                        ),
                      ),
                    ),
                  )
                else if (product.isSale)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0DDDB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'EXCLUSIVE',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: Color(0xFF6F6149),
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1C1C19),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF524340),
            ),
          ),
        ],
      ),
    );
  }

  void _showSortSheet() {
    final options = ['Newest', 'Price: Low to High', 'Price: High to Low'];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SORT BY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: Color(0xFF524340),
              ),
            ),
            const SizedBox(height: 16),
            ...options.map((opt) => GestureDetector(
                  onTap: () {
                    setState(() => _sortBy = opt);
                    Navigator.pop(context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          opt,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: _sortBy == opt
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: _sortBy == opt
                                ? AppColors.primaryColor
                                : const Color(0xFF1C1C19),
                          ),
                        ),
                        if (_sortBy == opt)
                          const Icon(Icons.check,
                              color: AppColors.primaryColor, size: 18),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
