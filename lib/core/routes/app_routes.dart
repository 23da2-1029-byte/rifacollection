import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/auth_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/products/product_listing_screen.dart';
import '../../screens/products/product_detail_screen.dart';
import '../../screens/wishlist/wishlist_screen.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../screens/order_confirmation/order_confirmation_screen.dart';
import '../../screens/order_history/order_history_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String productListing = '/products';
  static const String productDetail = '/product-detail';
  static const String wishlist = '/wishlist';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation';
  static const String orderHistory = '/order-history';
  static const String search = '/search';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';

  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    auth: (context) => const AuthScreen(),
    home: (context) => const HomeScreen(),
    productListing: (context) => const ProductListingScreen(),
    productDetail: (context) => const ProductDetailScreen(),
    wishlist: (context) => const WishlistScreen(),
    cart: (context) => const CartScreen(),
    checkout: (context) => const CheckoutScreen(),
    orderConfirmation: (context) => const OrderConfirmationScreen(),
    orderHistory: (context) => const OrderHistoryScreen(),
    search: (context) => const SearchScreen(),
    profile: (context) => const ProfileScreen(),
    editProfile: (context) => const EditProfileScreen(),
  };
}
