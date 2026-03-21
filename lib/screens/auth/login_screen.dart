import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../navigation/app_router.dart';
import '../../theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _phoneFocusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      final has = _phoneController.text.isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  // ── Validation ─────────────────────────────────────────────────────────────

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your phone number';
    if (value.length != 10) return 'Enter a valid 10-digit number';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
      return 'Enter a valid Indian mobile number';
    }
    return null;
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _sendOTP() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    await authProvider.sendOTP(_phoneController.text.trim());

    if (!mounted) return;

    if (authProvider.step == AuthStep.otpSent) {
      context.push(AppRoutes.otp, extra: _phoneController.text.trim());
    } else if (authProvider.step == AuthStep.error) {
      _showError(authProvider.errorMessage ?? 'Failed to send OTP');
      authProvider.clearError();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── UI ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 52),
                    _buildLogo(),
                    const SizedBox(height: 20),
                    _buildHeading(),
                    const SizedBox(height: 40),
                    _buildPhoneForm(),
                    const SizedBox(height: 20),
                    _buildSendOTPButton(),
                    const SizedBox(height: 20),
                    _buildTermsText(),
                  ],
                ),
              ),
            ),
            // "Powered by" pinned at bottom
            _buildPoweredByFooter(),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  // ── Logo ───────────────────────────────────────────────────────────────────
  // Circular avatar matching the delivery-boy illustration in the reference.
  // Replace Stack children with Image.asset('assets/images/logo.png') once
  // the actual asset is added to assets/images/.

  Widget _buildLogo() {
    return Container(
      width: 104,
      height: 104,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFF0EBE0),
      ),
      child: ClipOval(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Warm gradient background to approximate the golden scooter circle
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xFFFFCC55), Color(0xFFD4881E)],
                  radius: 0.75,
                ),
              ),
            ),
            // Delivery-boy placeholder icon — swap with actual logo asset
            const Icon(
              Icons.delivery_dining_rounded,
              size: 56,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  // ── Heading ────────────────────────────────────────────────────────────────

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: const [
        Text(
          'Singarayakonda Boys',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Welcome back!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ── Phone Form ─────────────────────────────────────────────────────────────

  Widget _buildPhoneForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter your phone number',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _phoneController,
            focusNode: _phoneFocusNode,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: _validatePhone,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
              letterSpacing: 1.2,
            ),
            decoration: InputDecoration(
              hintText: 'Phone Number',
              hintStyle: const TextStyle(
                fontSize: 15,
                color: AppColors.textHint,
                letterSpacing: 0,
                fontWeight: FontWeight.w400,
              ),
              // Gray pill "+91" prefix matching reference
              prefixIcon: _PhonePrefixWidget(),
              // Clear × button on right when text is present
              suffixIcon: _hasText
                  ? GestureDetector(
                      onTap: () => _phoneController.clear(),
                      child: const Icon(
                        Icons.cancel_rounded,
                        color: AppColors.textHint,
                        size: 20,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: AppColors.cardBackground,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.border, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.textPrimary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.error, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.error, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Send OTP Button ────────────────────────────────────────────────────────

  Widget _buildSendOTPButton() {
    return Consumer<AuthProvider>(
      builder: (_, authProvider, __) {
        final isLoading = authProvider.step == AuthStep.sendingOTP;
        return SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: isLoading ? null : _sendOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
              disabledBackgroundColor: AppColors.textSecondary,
            ),
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Send OTP',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
          ),
        );
      },
    );
  }

  // ── Terms ──────────────────────────────────────────────────────────────────

  Widget _buildTermsText() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: const TextStyle(
          fontSize: 12.5,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        children: [
          const TextSpan(text: 'By continuing, you agree to our '),
          WidgetSpan(
            child: GestureDetector(
              onTap: () {},
              child: const Text(
                'Terms & Privacy Policy',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Powered-by Footer ──────────────────────────────────────────────────────

  Widget _buildPoweredByFooter() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(fontSize: 12.5, color: AppColors.textHint),
        children: [
          TextSpan(text: 'Powered by '),
          TextSpan(
            text: 'Singarayakonda Boys',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── +91 Gray-Pill Prefix ────────────────────────────────────────────────────────

class _PhonePrefixWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Gray pill matching reference design
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '+91',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Vertical separator
          Container(width: 1.5, height: 22, color: AppColors.border),
        ],
      ),
    );
  }
}
