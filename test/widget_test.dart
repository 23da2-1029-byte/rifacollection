// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rifacollection/app.dart';
import 'package:rifacollection/providers/app_provider.dart';
import 'package:rifacollection/providers/cart_provider.dart';
import 'package:rifacollection/providers/wishlist_provider.dart';
import 'package:rifacollection/providers/order_provider.dart';
import 'package:rifacollection/providers/user_provider.dart';
import 'package:rifacollection/screens/splash/splash_screen.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    final binding = tester.binding;
    binding.window.physicalSizeTestValue = const Size(1080, 1920);
    binding.window.devicePixelRatioTestValue = 1.0;
    addTearDown(() {
      binding.window.clearPhysicalSizeTestValue();
      binding.window.clearDevicePixelRatioTestValue();
    });

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => WishlistProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
          ChangeNotifierProvider(create: (_) => UserProvider()),
        ],
        child: MyApp(home: const SplashScreen()),
      ),
    );

    await tester.pumpAndSettle();

    // Verify that the splash screen is displayed
    expect(find.text('RIFA COLLECTION'), findsWidgets);
  });
}
