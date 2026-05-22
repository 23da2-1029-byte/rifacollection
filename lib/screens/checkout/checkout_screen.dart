import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/user_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();

  final int _currentStep = 0;
  String _paymentMethod = 'cod';

  @override
  void initState() {
    super.initState();
    final user =
        Provider.of<UserProvider>(context, listen: false).user;
    _fullNameController.text = user.fullName;
    _phoneController.text = user.phone;
    _streetController.text = user.address;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    super.dispose();
  }

  void _placeOrder() {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final orders = Provider.of<OrderProvider>(context, listen: false);
    if (cart.items.isEmpty) return;

    final address =
        '${_streetController.text}, ${_cityController.text} ${_postalController.text}';
    orders.placeOrder(List.from(cart.items), cart.totalPrice, address);
    cart.clearCart();
    Navigator.pushReplacementNamed(context, AppRoutes.orderConfirmation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.fromLTRB(24, 0, 24, 160),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        _buildStepIndicator(),
                        const SizedBox(height: 32),
                        _buildShippingSection(),
                        const SizedBox(height: 32),
                        _buildPaymentSection(),
                        const SizedBox(height: 32),
                        _buildOrderSummaryCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomBar(),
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
          const Expanded(
            child: Text(
              'CHECKOUT',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
                color: Color(0xFF3B2A2A),
                letterSpacing: 2.5,
              ),
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['Delivery', 'Payment', 'Review'];
    return Stack(
      alignment: Alignment.center,
      children: [
        // Connecting line
        Positioned(
          left: 0,
          right: 0,
          child: Container(
            height: 1,
            color: const Color(0xFFD7C2BD).withValues(alpha: 0.4),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(steps.length, (i) {
            final isActive = i == _currentStep;
            final isDone = i < _currentStep;
            return Container(
              color: AppColors.backgroundColor,
              padding: EdgeInsets.only(
                left: i == 0 ? 0 : 8,
                right: i == steps.length - 1 ? 0 : 8,
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive || isDone
                          ? const Color(0xFFC9897A)
                          : const Color(0xFFE5E2DD),
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 18)
                          : Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isActive
                                    ? Colors.white
                                    : const Color(0xFF524340),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[i].toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.w500,
                      letterSpacing: 1.5,
                      color: isActive
                          ? AppColors.primaryColor
                          : const Color(0xFF84736F),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildShippingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shipping Address',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1C1C19),
          ),
        ),
        const SizedBox(height: 20),
        _inputField('FULL NAME', 'Evelyn Thorne', _fullNameController),
        const SizedBox(height: 16),
        _inputField('PHONE NUMBER', '+44 7700 900000', _phoneController,
            type: TextInputType.phone),
        const SizedBox(height: 16),
        _inputField('STREET ADDRESS', '22B Baker Street', _streetController),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _inputField('CITY', 'London', _cityController),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _inputField(
                  'POSTAL CODE', 'NW1 6XE', _postalController),
            ),
          ],
        ),
      ],
    );
  }

  Widget _inputField(
    String label,
    String placeholder,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: Color(0xFF84736F),
            ),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: type,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1C1C19)),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(
                fontSize: 14, color: Color(0xFFD7C2BD)),
            filled: true,
            fillColor: const Color(0xFFE5E2DD),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFFC9897A), width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1C1C19),
          ),
        ),
        const SizedBox(height: 16),
        // Cash on Delivery — active
        GestureDetector(
          onTap: () => setState(() => _paymentMethod = 'cod'),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFC9897A).withValues(alpha: 0.2),
              ),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x063B2A2A),
                    blurRadius: 12,
                    offset: Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.payments_outlined,
                    color: AppColors.primaryColor, size: 24),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Cash on Delivery',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1C1C19),
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFC9897A), width: 2),
                  ),
                  child: _paymentMethod == 'cod'
                      ? Center(
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFC9897A),
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Credit/Debit Card — disabled
        Opacity(
          opacity: 0.45,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EDE9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.credit_card_outlined,
                    color: Color(0xFF524340), size: 24),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Credit or Debit Card',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1C1C19),
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFD7C2BD), width: 2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummaryCard() {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F3EE),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              // Stacked thumbnails
              SizedBox(
                width: cart.items.length > 1 ? 56 : 40,
                height: 52,
                child: Stack(
                  children: cart.items
                      .take(3)
                      .toList()
                      .asMap()
                      .entries
                      .map((e) => Positioned(
                            left: e.key * 14.0,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 40,
                                height: 52,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                ),
                                child: Image.network(
                                  e.value.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, _) =>
                                      Container(
                                          color: AppColors.secondaryColor),
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1C1C19),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${cart.totalItems} items • \$${cart.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF84736F),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: Color(0xFF84736F), size: 22),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        const deliveryFee = 12.0;
        final total = cart.totalPrice + deliveryFee;
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A3B2A2A),
                blurRadius: 24,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL PAYABLE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: Color(0xFF84736F),
                      ),
                    ),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _placeOrder,
                  icon: const Icon(Icons.lock_outline,
                      color: Color(0xFF50241A), size: 18),
                  label: const Text(
                    'PLACE ORDER',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: Color(0xFF50241A),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC9897A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
