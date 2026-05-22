import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/user_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  int _tabIndex = 0; // 0 = Login, 1 = Register
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regConfirmController = TextEditingController();

  bool _loginPasswordVisible = false;
  bool _regPasswordVisible = false;
  bool _regConfirmVisible = false;

  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regConfirmController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);
    final error = await _authService.signIn(
      _emailController.text,
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.errorColor,
        ),
      );
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;
    final userProfile = await _firestoreService.getUserProfile(uid);
    if (!mounted) return;

    if (userProfile != null) {
      Provider.of<UserProvider>(context, listen: false)
          .updateUser(userProfile);
    }
    Provider.of<CartProvider>(context, listen: false).setUserId(uid);
    Provider.of<WishlistProvider>(context, listen: false).setUserId(uid);
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your email address above first.'),
          backgroundColor: AppColors.errorColor,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    final error = await _authService.forgotPassword(email);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.errorColor),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset link sent! Check your inbox.'),
          backgroundColor: Color(0xFF909D89),
        ),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    final error = await _authService.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.errorColor),
      );
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;
    final userProfile = await _firestoreService.getUserProfile(uid);
    if (!mounted) return;

    if (userProfile != null) {
      Provider.of<UserProvider>(context, listen: false).updateUser(userProfile);
    }
    Provider.of<CartProvider>(context, listen: false).setUserId(uid);
    Provider.of<WishlistProvider>(context, listen: false).setUserId(uid);
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  Future<void> _handleRegister() async {
    if (_regPasswordController.text != _regConfirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match.'),
          backgroundColor: AppColors.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final error = await _authService.signUp(
      _regNameController.text,
      _regEmailController.text,
      _regPasswordController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.errorColor,
        ),
      );
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;
    final newUser = UserModel(
      id: uid,
      fullName: _regNameController.text.trim(),
      email: _regEmailController.text.trim(),
      phone: '',
      address: '',
    );
    await _firestoreService.saveUserProfile(uid, newUser);
    if (!mounted) return;

    Provider.of<UserProvider>(context, listen: false).updateUser(newUser);
    Provider.of<CartProvider>(context, listen: false).setUserId(uid);
    Provider.of<WishlistProvider>(context, listen: false).setUserId(uid);
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // Background blobs
          Positioned(
            top: -80,
            right: -80,
            child: _blob(320, const Color(0xFFF0DDBF), 0.20),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: _blob(280, const Color(0xFF909D89), 0.10),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 48),

                  // Brand header — centered
                  _buildHeader(),
                  const SizedBox(height: 40),

                  // Tab bar
                  _buildTabBar(),

                  // Form
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: _tabIndex == 0
                        ? _buildLoginForm()
                        : _buildRegisterForm(),
                  ),

                  const SizedBox(height: 40),

                  // Editorial accent image
                  _buildAccentImage(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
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

  Widget _buildHeader() {
    return Column(
      children: [
        const Text(
          'RIFA COLLECTION',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w400,
            letterSpacing: 6.0,
            color: Color(0xFF3B2A2A),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'THE DIGITAL ATELIER',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            letterSpacing: 4.0,
            color: const Color(0xFF524340).withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFD7C2BD).withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTab('LOGIN', 0),
          const SizedBox(width: 48),
          _buildTab('REGISTER', 1),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isActive = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.5,
                color: isActive
                    ? const Color(0xFFC9897A)
                    : const Color(0xFF524340).withValues(alpha: 0.4),
              ),
            ),
          ),
          Container(
            height: 2,
            width: label.length * 9.0,
            color: isActive ? const Color(0xFFC9897A) : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilledField(
          label: 'EMAIL ADDRESS',
          hint: 'atelier@rifacollection.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _buildFilledField(
          label: 'PASSWORD',
          hint: '••••••••',
          controller: _passwordController,
          obscureText: !_loginPasswordVisible,
          suffixIcon: GestureDetector(
            onTap: () => setState(
                () => _loginPasswordVisible = !_loginPasswordVisible),
            child: Icon(
              _loginPasswordVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: const Color(0xFF84736F),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: _handleForgotPassword,
            child: const Text(
              'Forgot Password?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: Color(0xFFC9897A),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        _buildPrimaryButton('Login', _isLoading ? null : _handleLogin),
        const SizedBox(height: 28),
        _buildDivider(),
        const SizedBox(height: 20),
        _buildGoogleButton(),
        const SizedBox(height: 28),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF524340).withValues(alpha: 0.7),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _tabIndex = 1),
                child: const Text(
                  'Register',
                  style: TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC9897A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilledField(
          label: 'FULL NAME',
          hint: 'Your full name',
          controller: _regNameController,
        ),
        const SizedBox(height: 16),
        _buildFilledField(
          label: 'EMAIL ADDRESS',
          hint: 'atelier@rifacollection.com',
          controller: _regEmailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _buildFilledField(
          label: 'PASSWORD',
          hint: '••••••••',
          controller: _regPasswordController,
          obscureText: !_regPasswordVisible,
          suffixIcon: GestureDetector(
            onTap: () =>
                setState(() => _regPasswordVisible = !_regPasswordVisible),
            child: Icon(
              _regPasswordVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: const Color(0xFF84736F),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildFilledField(
          label: 'CONFIRM PASSWORD',
          hint: '••••••••',
          controller: _regConfirmController,
          obscureText: !_regConfirmVisible,
          suffixIcon: GestureDetector(
            onTap: () =>
                setState(() => _regConfirmVisible = !_regConfirmVisible),
            child: Icon(
              _regConfirmVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: const Color(0xFF84736F),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 32),
        _buildPrimaryButton('Register', _isLoading ? null : _handleRegister),
        const SizedBox(height: 28),
        _buildDivider(),
        const SizedBox(height: 20),
        _buildGoogleButton(),
        const SizedBox(height: 28),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account? ',
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF524340).withValues(alpha: 0.7),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _tabIndex = 0),
                child: const Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC9897A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilledField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 3.2,
              color: const Color(0xFF524340).withValues(alpha: 0.8),
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14, color: Color(0xFF1C1C19)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 14,
                color: const Color(0xFF524340).withValues(alpha: 0.3),
              ),
              suffixIcon: suffixIcon != null
                  ? Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: suffixIcon,
                    )
                  : null,
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              filled: true,
              fillColor: const Color(0xFFF6F3EE),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: const Color(0xFFC9897A).withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFC9897A),
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0xFFC9897A).withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFD7C2BD).withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'or continue with',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 3.0,
              fontWeight: FontWeight.w500,
              color: Color(0xFF84736F),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFD7C2BD).withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: _isLoading ? null : _handleGoogleSignIn,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
              color: const Color(0xFFD7C2BD).withValues(alpha: 0.4), width: 1),
          backgroundColor: Colors.white.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CustomPaint(painter: _GoogleLogoPainter()),
            ),
            const SizedBox(width: 12),
            Text(
              'SIGN IN WITH GOOGLE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.0,
                color: const Color(0xFF524340).withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccentImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Opacity(
            opacity: 0.30,
            child: ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0,      0,      0,      1, 0,
              ]),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuB_PJBLut8Li9mQ7Yj8OnMDuOAiUsnmgHb5hnmLglntG23XJ6TfzQlyMBOrUeNZSyVlgrK5S6-Y5OQo2Fo083ukGzL2FgpsO446NiQWDYhRe4Nk7ip--35bV0F_evg5v0U5EYAU5E88mXXDfG45t8qh8RI6wTgsF7jV3zoz0rYk-DJ8qEOZizGUgID6cZnXwll7T4wmLReNEN2WAZzQ2X8NzKAxH4DpmOvTze3n0g-DDowz6zZLmS4W22pXAkN7pBnaBtG-wD96bB4',
                fit: BoxFit.cover,
                errorBuilder: (context, error, _) =>
                    Container(color: const Color(0xFFE5E2DD)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paths = [
      (
        Path()
          ..moveTo(w * 0.961, h * 0.511)
          ..cubicTo(w * 0.961, h * 0.476, w * 0.958, h * 0.443, w * 0.952, h * 0.411)
          ..lineTo(w * 0.5, h * 0.411)
          ..lineTo(w * 0.5, h * 0.605)
          ..lineTo(w * 0.758, h * 0.605)
          ..cubicTo(w * 0.747, h * 0.668, w * 0.711, h * 0.722, w * 0.657, h * 0.757)
          ..lineTo(w * 0.818, h * 0.883)
          ..cubicTo(w * 0.914, h * 0.795, w * 0.961, h * 0.665, w * 0.961, h * 0.511)
          ..close(),
        const Color(0xFF4285F4),
      ),
      (
        Path()
          ..moveTo(w * 0.5, h * 1.0)
          ..cubicTo(w * 0.635, h * 1.0, w * 0.748, h * 0.955, w * 0.818, h * 0.883)
          ..lineTo(w * 0.657, h * 0.757)
          ..cubicTo(w * 0.613, h * 0.786, w * 0.560, h * 0.803, w * 0.5, h * 0.803)
          ..cubicTo(w * 0.370, h * 0.803, w * 0.260, h * 0.719, w * 0.220, h * 0.604)
          ..lineTo(w * 0.053, h * 0.737)
          ..cubicTo(w * 0.124, h * 0.877, w * 0.302, h * 1.0, w * 0.5, h * 1.0)
          ..close(),
        const Color(0xFF34A853),
      ),
      (
        Path()
          ..moveTo(w * 0.220, h * 0.604)
          ..cubicTo(w * 0.210, h * 0.574, w * 0.204, h * 0.543, w * 0.204, h * 0.511)
          ..cubicTo(w * 0.204, h * 0.479, w * 0.210, h * 0.448, w * 0.220, h * 0.418)
          ..lineTo(w * 0.053, h * 0.285)
          ..cubicTo(-w * 0.016, h * 0.427, -w * 0.016, h * 0.595, w * 0.053, h * 0.737)
          ..close(),
        const Color(0xFFFBBC05),
      ),
      (
        Path()
          ..moveTo(w * 0.5, h * 0.219)
          ..cubicTo(w * 0.566, h * 0.219, w * 0.624, h * 0.242, w * 0.670, h * 0.285)
          ..lineTo(w * 0.813, h * 0.143)
          ..cubicTo(w * 0.747, h * 0.082, w * 0.634, h * 0.044, w * 0.5, h * 0.044)
          ..cubicTo(w * 0.302, h * 0.044, w * 0.124, h * 0.167, w * 0.053, h * 0.307)
          ..lineTo(w * 0.220, h * 0.440)
          ..cubicTo(w * 0.260, h * 0.325, w * 0.370, h * 0.219, w * 0.5, h * 0.219)
          ..close(),
        const Color(0xFFEA4335),
      ),
    ];

    for (final (path, color) in paths) {
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
