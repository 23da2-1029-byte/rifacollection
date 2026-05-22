import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  String get _orderId {
    final ts = DateTime.now().millisecondsSinceEpoch % 100000;
    return '#RF-${ts.toString().substring(0, 4)}-0${ts % 100}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Column(
                  children: [
                    _buildConfirmationCard(context),
                    const SizedBox(height: 32),
                    _buildEditorialDecor(),
                    const SizedBox(height: 32),
                    _buildSupportFooter(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(
          'RIFA COLLECTION',
          style: const TextStyle(
            fontSize: 20,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            color: AppColors.primaryColor,
            letterSpacing: 4.0,
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: const Color(0xFFF0DDDB),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A3B2A2A),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // Check circle
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: const Color(0xFF909D89).withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              size: 52,
              color: Color(0xFF566250),
            ),
          ),
          const SizedBox(height: 24),

          // Title
          const Text(
            'Order Placed!',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w400,
              color: Color(0xFF1C1C19),
            ),
          ),
          const SizedBox(height: 12),

          // Thank you text
          const Text(
            'Thank you for shopping with Rifa Collection.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF6F6149),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),

          // Order ID
          Text(
            'ORDER ID: $_orderId',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 2.0,
              color: const Color(0xFF6F6149).withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 32),

          // Track Order button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.orderHistory),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC9897A),
                foregroundColor: const Color(0xFF50241A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                'Track Order',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Continue Shopping button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, AppRoutes.home),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                    color: AppColors.primaryColor, width: 1.2),
                foregroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                'Continue Shopping',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorialDecor() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Fashion image
        Expanded(
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuAO-svom0bkwJWXbhDZtKnTo__L_pOQmK0mMv9P1vG0SLd5eHG-dg_BodFz7JZ1WZaKKia--S19io1DaE0g6nuE5nfMceGXim5g9PVXKEWVXkSjbrqKX_9aGvZ_jlNRcXTNN9w0tQLypp8BcEEluJFLeTcLj45TWn4ePJ7u8_bFJ61B4g9Y2BTX9v_gJBVB80xBI9Z9xJaGxIcaaamCAH1aqG7O1qiz-y8uu_Ev5SZe929LG7I3_sN1YlzVb7_sYT4lmCFQfstUB3s',
                fit: BoxFit.cover,
                color: Colors.black.withValues(alpha: 0.12),
                colorBlendMode: BlendMode.darken,
                errorBuilder: (context, error, _) =>
                    Container(color: AppColors.secondaryColor),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),

        // Quote text
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Handcrafted with care for your conscious closet.',
                  style: TextStyle(
                    fontSize: 17,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w400,
                    color: AppColors.primaryColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 32,
                  height: 1,
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupportFooter() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'Need assistance?  ',
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.5,
          color: Color(0xFF84736F),
        ),
        children: [
          WidgetSpan(
            child: GestureDetector(
              onTap: () {},
              child: const Text(
                'Contact Atelier Support',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF84736F),
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFFC9897A),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
