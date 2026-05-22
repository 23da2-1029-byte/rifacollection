import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/app_provider.dart';

class BottomNavBar extends StatelessWidget {
  final Function(int) onTabSelected;

  const BottomNavBar({super.key, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        final currentIndex = appProvider.currentNavIndex;
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xCCFFFFFF),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: Color(0x0A3B2A2A),
                blurRadius: 32,
                offset: Offset(0, -12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) {
                appProvider.setNavIndex(index);
                onTabSelected(index);
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: AppColors.primaryColor,
              unselectedItemColor: const Color(0xFFA08070),
              selectedLabelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
              items: [
                BottomNavigationBarItem(
                  icon: Icon(currentIndex == 0 ? Icons.home : Icons.home_outlined),
                  label: 'HOME',
                ),
                BottomNavigationBarItem(
                  icon: Icon(currentIndex == 1 ? Icons.grid_view : Icons.grid_view_outlined),
                  label: 'PRODUCTS',
                ),
                BottomNavigationBarItem(
                  icon: Icon(currentIndex == 2 ? Icons.favorite : Icons.favorite_border),
                  label: 'WISHLIST',
                ),
                BottomNavigationBarItem(
                  icon: Icon(currentIndex == 3 ? Icons.shopping_cart : Icons.shopping_cart_outlined),
                  label: 'CART',
                ),
                BottomNavigationBarItem(
                  icon: Icon(currentIndex == 4 ? Icons.person : Icons.person_outline),
                  label: 'PROFILE',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
