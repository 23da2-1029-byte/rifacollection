import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/dummy_data.dart';
import '../../models/product_model.dart';
import '../../services/firestore_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  List<ProductModel> _allProducts = [];
  List<String> _recentSearches = [];
  StreamSubscription<List<ProductModel>>? _productsSub;

  @override
  void initState() {
    super.initState();
    _recentSearches = List<String>.from(DummyData.recentSearches);
    _searchController.addListener(() => setState(() {}));
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());

    _productsSub = FirestoreService().getProducts().listen((products) {
      if (mounted) setState(() => _allProducts = products);
    });
  }

  @override
  void dispose() {
    _productsSub?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<ProductModel> get _results {
    final q = _searchController.text.toLowerCase();
    if (q.isEmpty) return [];
    return _allProducts
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  void _removeRecent(String term) =>
      setState(() => _recentSearches.remove(term));

  void _applySearch(String term) {
    _searchController.text = term;
    _searchController.selection =
        TextSelection.fromPosition(TextPosition(offset: term.length));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildSearchBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                child: query.isEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRecentSearches(),
                          const SizedBox(height: 32),
                          _buildTrendingSection(),
                        ],
                      )
                    : _buildLiveResults(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back,
                color: AppColors.primaryColor, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'RIFA COLLECTION',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF3B2A2A),
                letterSpacing: 2.0,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
            child: const Icon(Icons.shopping_bag_outlined,
                color: AppColors.primaryColor, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E2DD),
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.search, color: Color(0xFF84736F), size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1C1C19),
                  fontWeight: FontWeight.w500,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search products…',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF84736F),
                    fontWeight: FontWeight.w400,
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                cursorColor: AppColors.primaryColor,
                cursorWidth: 1.5,
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _searchController.clear()),
                child: const Icon(Icons.close,
                    color: Color(0xFF84736F), size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Searches',
          style: TextStyle(
            fontSize: 20,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            color: Color(0xFF1C1C19),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _recentSearches.map((term) {
            return GestureDetector(
              onTap: () => _applySearch(term),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F3EE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      term,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1C1C19),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _removeRecent(term),
                      child: const Icon(Icons.close,
                          size: 15, color: Color(0xFF84736F)),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTrendingSection() {
    final trending = [
      {
        'name': 'Asymmetric Linen Dress',
        'category': 'Apparel',
        'price': '\$189',
        'badge': 'New In',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuA8aRq1-kyxi_7juWcq2m5aP9NfkLY1ILe4P3iqY2zi2aGomSoUrdFEcg0tGILBOfZwehgjN8MSdyILB8CZcK82ZWFDPePc9TTyaidb8G5LwjBVS_V6J-uzqgnyKzEZWpx8RF5Ba9VBGpMnwi3wF8uo2YqiDSG9AVqQakZtOtErkIY-6cPPiCYrxSWiteoAACp4ap8zsPJMmwivPtY9z1beDa8gEgl3nxXOjqYW-9B-KNiDkU5nZDC8xkc-5UBfdRHQAvUW-Zvpss4',
      },
      {
        'name': 'Soft Leather Tote',
        'category': 'Accessories',
        'price': '\$320',
        'badge': '',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBAPb7qW0_MEhum1G5_d80fc1Sp1CcFbe1HitDB3xjywb9VB3hwQR5ENcjs3FPzWltJp51cZtgmfIxyDDppO6YPkKUgktc_6RGJwuP6LntFubuBiR8zd9eqbwfZ_vOAmwUwnxLAcEKRdSeSRFWuxepYb6uiaLkMJwLJMDyUehkhPqQgxvQ5QN1TuQzNPgUiT3J2OHKeh-8h6Lb0HVWxs4AukGQ1rf2Pr6EWOItLTku8NFiIWlvD7XeSiYlYjJy_Z5PyE4wsvpqaiEs',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Trending Now',
              style: TextStyle(
                fontSize: 22,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1C1C19),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.productListing),
              child: const Text(
                'VIEW ALL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Color(0xFF865043),
                  decoration: TextDecoration.underline,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: trending.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, i) {
              final item = trending[i];
              return SizedBox(
                width: 200,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(item['image']!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, _) =>
                                    Container(
                                        color: AppColors.secondaryColor)),
                            if (item['badge']!.isNotEmpty)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF909D89),
                                    borderRadius:
                                        BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    item['badge']!.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: Color(0xFF293425),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name']!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1C1C19),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['category']!.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.5,
                                color: Color(0xFF84736F),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item['price']!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF865043),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLiveResults() {
    final results = _results;

    if (results.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 60),
          child: Text(
            'No products found',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF84736F),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Live Results',
          style: TextStyle(
            fontSize: 20,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            color: Color(0xFF1C1C19),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7F2),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            children: results.map((product) {
              return GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.productDetail,
                  arguments: product.id,
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 60,
                          height: 76,
                          child: product.imageUrl.isNotEmpty
                              ? Image.network(
                                  product.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, _) =>
                                      Container(
                                          color: AppColors.secondaryColor),
                                )
                              : Container(color: AppColors.secondaryColor),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1C1C19),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${product.category} • Apparel',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF84736F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF865043),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Icon(Icons.chevron_right,
                              size: 18, color: Color(0xFFD7C2BD)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
