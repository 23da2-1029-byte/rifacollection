import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Decorative background blobs
            Positioned(
              top: -96,
              left: -96,
              child: _blob(256, const Color(0xFFF0DDBF), 0.20),
            ),
            Positioned(
              top: size.height * 0.5 - 160,
              right: -128,
              child: _blob(320, const Color(0xFFC9897A), 0.10),
            ),

            // Main content
            Column(
              children: [
                // Brand section — vertically centered above image
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Brand name
                      const Text(
                        'RIFA COLLECTION',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 6.0,
                          color: Color(0xFF1C1C19),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tagline
                      Text(
                        'Style for every day.',
                        style: TextStyle(
                          fontSize: 15,
                          color: const Color(0xFF1C1C19).withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Editorial image — 4:5 aspect ratio
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: AspectRatio(
                          aspectRatio: 4 / 5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Slight desaturation (grayscale 20%)
                                ColorFiltered(
                                  colorFilter: const ColorFilter.matrix([
                                    0.837, 0.143, 0.014, 0, 0,
                                    0.043, 0.857, 0.014, 0, 0,
                                    0.043, 0.143, 0.814, 0, 0,
                                    0,     0,     0,     1, 0,
                                  ]),
                                  child: Opacity(
                                    opacity: 0.9,
                                    child: Image.network(
                                      'https://lh3.googleusercontent.com/aida-public/AB6AXuDrP6QWFkY0Wxpwwd3-zc8X23KZdb0br0sjtOZ456kOc9_xtLI48Cmx9U2lahRo2utxAumdVIymtHFFYSJLg2d5glWidwT4OTx11ogvGswjQrW3AZma3KkB30wzxhcq4jQ4u-Y6YSsYvlZ-VaqGSG06U0yNaAVewDFbn7hoMUQKo4mAyApXcBuKyG-KP0E-jhP9NMPkhdDLpfaQjN26CemcxqPbBgYNmKUqo-_ZiVlVkvVh9m4AQBwxejYzC6Es-LA10DbJpiG17JE',
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, _) =>
                                          Container(
                                              color: AppColors.secondaryColor),
                                    ),
                                  ),
                                ),
                                // Decorative primary tint overlay
                                Container(
                                  color: const Color(0xFF865043)
                                      .withValues(alpha: 0.05),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Footer — "Get Started" + EST. 2024
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(32, 24, 32, 40),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                              context, AppRoutes.auth),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC9897A),
                            foregroundColor: const Color(0xFF350F07),
                            elevation: 1,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // EST. 2024 anchor
                      Opacity(
                        opacity: 0.4,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(width: 32, height: 1,
                                color: const Color(0xFF1C1C19)),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                'EST. 2024',
                                style: TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 3.0,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1C1C19),
                                ),
                              ),
                            ),
                            Container(width: 32, height: 1,
                                color: const Color(0xFF1C1C19)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: const SizedBox.expand(),
      ),
    );
  }
}
