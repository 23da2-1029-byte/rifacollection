import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/app_text_styles.dart';
import 'core/routes/app_routes.dart';
import 'screens/home/home_screen.dart';
import 'screens/splash/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // ── Theme ─────────────────────────────────────────────────────────────────
  //
  // Extracted into a method so it is defined exactly once and reused by both
  // the loading-state MaterialApp and the main MaterialApp.

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primaryColor,
      secondaryHeaderColor: AppColors.secondaryColor,
      scaffoldBackgroundColor: AppColors.backgroundColor,
      fontFamily: 'DM Sans',
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textColor),
        titleTextStyle: AppTextStyles.headingMedium,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.headingLarge,
        displayMedium: AppTextStyles.headingMedium,
        bodyLarge: AppTextStyles.bodyText,
        bodyMedium: AppTextStyles.bodySmall,
        labelLarge: AppTextStyles.buttonText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryColor,
          side: const BorderSide(color: AppColors.primaryColor, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.mocha),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.mocha),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.primaryColor,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        filled: true,
        fillColor: AppColors.surfaceColor,
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // ── Loading splash while Firebase resolves auth state ──────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(),
            home: const Scaffold(
              backgroundColor: AppColors.backgroundColor,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          );
        }

        // ── Main app ───────────────────────────────────────────────────────
        //
        // IMPORTANT: We use `home:` here, NOT `initialRoute`.
        //
        // When `initialRoute` is set to anything other than '/' (e.g.
        // '/home'), Flutter's Navigator automatically pushes the default
        // route '/' onto the stack first as a foundation.  Because '/' has
        // no entry in AppRoutes.routes and no `home` widget is provided,
        // _routeNamed('/') returns null.  Flutter's internal null-check
        // operator on that result throws "Unexpected null value"
        // (TypeErrorImpl on Flutter web).
        //
        // Using `home:` directly sidesteps this: the first item on the stack
        // is the widget we supply — no implicit '/' resolution needed.
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(),

          // Choose the correct root screen based on auth state.
          // • Logged in  → go straight to HomeScreen
          // • Not logged in → show SplashScreen (which navigates to AuthScreen)
          home: snapshot.hasData
              ? const HomeScreen()
              : const SplashScreen(),

          // Named routes are still available for all pushNamed / pushReplacementNamed calls.
          // Note: AppRoutes.routes must NOT contain an entry for '/' when
          // `home` is set — and it doesn't (all keys start with '/home',
          // '/splash', '/auth', etc.).
          routes: AppRoutes.routes,
        );
      },
    );
  }
}
