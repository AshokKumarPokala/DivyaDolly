import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../navigation/app_router.dart';
import '../../theme/app_colors.dart';

/// Combined OTP verification + profile setup screen.
/// Matches the reference image exactly:
///   • "Verify OTP" centered heading
///   • "Enter the 4-digit code sent to +91 XXXXX XXXXX"
///   • 4 large OTP boxes
///   • "Paste OTP" gray-pill button
///   • "Resend OTP in 28seconds" gray-pill button (countdown)
///   • Horizontal divider
///   • "Complete Your Profile" section (First Name, Last Name, Verify button)
class OTPScreen extends StatefulWidget {
  final String phoneNumber;

  const OTPScreen({super.key, required this.phoneNumber});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  // OTP
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();

  // Profile fields (shown on same screen after OTP section)
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _profileFormKey = GlobalKey<FormState>();

  // Resend countdown — 28 seconds exactly as in reference
  static const int _countdownSeconds = 28;
  int _secondsLeft = _countdownSeconds;
  Timer? _timer;
  bool _canResend = false;

  // Whether OTP is verified and profile form should be shown
  bool _otpVerified = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // ── Timer ──────────────────────────────────────────────────────────────────

  void _startCountdown() {
    setState(() {
      _secondsLeft = _countdownSeconds;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  // ── Paste OTP ─────────────────────────────────────────────────────────────

  Future<void> _pasteOTP() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) {
      _otpController.setText(digits.substring(0, 4));
    }
  }

  // ── Verify OTP ─────────────────────────────────────────────────────────────

  Future<void> _verifyOTP(String otp) async {
    if (otp.length < 4) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verifyOTP(otp);

    if (!mounted) return;

    if (success) {
      if (authProvider.isProfileComplete) {
        // Returning user — go directly to home
        context.go(AppRoutes.home);
      } else {
        // New user — show profile form on this screen
        setState(() => _otpVerified = true);
      }
    } else {
      _otpController.clear();
      _showError(authProvider.errorMessage ?? 'Invalid OTP');
      authProvider.clearError();
    }
  }

  // ── Resend OTP ─────────────────────────────────────────────────────────────

  Future<void> _resendOTP() async {
    if (!_canResend) return;
    _otpController.clear();
    final authProvider = context.read<AuthProvider>();
    await authProvider.resendOTP(widget.phoneNumber);
    if (!mounted) return;
    if (authProvider.step == AuthStep.otpSent) {
      _startCountdown();
      _showSuccess('OTP resent successfully');
    } else if (authProvider.step == AuthStep.error) {
      _showError(authProvider.errorMessage ?? 'Failed to resend OTP');
      authProvider.clearError();
    }
  }

  // ── Save Profile ───────────────────────────────────────────────────────────

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!_profileFormKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.saveProfile(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
    );

    if (!mounted) return;
    if (success) {
      context.go(AppRoutes.home);
    } else {
      _showError(authProvider.errorMessage ?? 'Failed to save profile');
      authProvider.clearError();
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ── Pinput Themes ──────────────────────────────────────────────────────────

  // Larger square boxes matching the reference (4 boxes, wide)
  PinTheme get _defaultPin => PinTheme(
        width: 68,
        height: 68,
        textStyle: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          border: Border.all(color: const Color(0xFFDDDDDD), width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
      );

  PinTheme get _focusedPin => _defaultPin.copyDecorationWith(
        border: Border.all(color: AppColors.textPrimary, width: 2),
        borderRadius: BorderRadius.circular(14),
      );

  PinTheme get _submittedPin => _defaultPin.copyDecorationWith(
        color: const Color(0xFFF5F5F5),
        border: Border.all(color: const Color(0xFFAAAAAA), width: 1.5),
        borderRadius: BorderRadius.circular(14),
      );

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              // ── "Verify OTP" heading ───────────────────────────────
              _buildHeading(),
              const SizedBox(height: 32),

              // ── 4-digit OTP boxes ──────────────────────────────────
              _buildOTPBoxes(),
              const SizedBox(height: 20),

              // ── Paste OTP button ───────────────────────────────────
              _buildPasteButton(),
              const SizedBox(height: 14),

              // ── Resend OTP in 28seconds button ─────────────────────
              _buildResendButton(),
              const SizedBox(height: 28),

              // ── Divider ────────────────────────────────────────────
              const Divider(color: Color(0xFFE0E0E0), thickness: 1),
              const SizedBox(height: 24),

              // ── Complete Your Profile section ──────────────────────
              _buildProfileSection(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Heading ────────────────────────────────────────────────────────────────

  Widget _buildHeading() {
    // Format phone: "83280 93378" style spacing
    final ph = widget.phoneNumber;
    final formatted = ph.length == 10
        ? '${ph.substring(0, 5)} ${ph.substring(5)}'
        : ph;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Verify OTP',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Enter the 4-digit code sent to',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '+91 $formatted',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ── 4-digit OTP Boxes ──────────────────────────────────────────────────────

  Widget _buildOTPBoxes() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        final isVerifying = auth.step == AuthStep.verifyingOTP;
        return Pinput(
          controller: _otpController,
          focusNode: _otpFocusNode,
          length: 4,
          defaultPinTheme: _defaultPin,
          focusedPinTheme: _focusedPin,
          submittedPinTheme: _submittedPin,
          enabled: !isVerifying && !_otpVerified,
          autofocus: true,
          hapticFeedbackType: HapticFeedbackType.lightImpact,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onCompleted: (otp) => _verifyOTP(otp),
          separatorBuilder: (_) => const SizedBox(width: 12),
        );
      },
    );
  }

  // ── Paste OTP Button ───────────────────────────────────────────────────────
  // Gray pill with clipboard icon — matches reference exactly.

  Widget _buildPasteButton() {
    return GestureDetector(
      onTap: _pasteOTP,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.content_paste_rounded,
                size: 16, color: AppColors.textSecondary),
            SizedBox(width: 8),
            Text(
              'Paste OTP',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Resend OTP Button ──────────────────────────────────────────────────────
  // Gray pill with countdown / active resend — matches reference exactly.

  Widget _buildResendButton() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        final isSending = auth.step == AuthStep.sendingOTP;
        final label = _canResend
            ? 'Resend OTP'
            : 'Resend OTP in ${_secondsLeft}seconds';

        return GestureDetector(
          onTap: _canResend && !isSending ? _resendOTP : null,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(24),
            ),
            child: isSending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.textSecondary),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: _canResend
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _canResend
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  // ── Complete Your Profile Section ──────────────────────────────────────────
  // Shown below divider — always visible (grayed out until OTP verified).

  Widget _buildProfileSection() {
    return Form(
      key: _profileFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Complete Your Profile',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'We need a few more details',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // First Name
          TextFormField(
            controller: _firstNameController,
            enabled: _otpVerified,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (v) {
              if (!_otpVerified) return null;
              if (v == null || v.trim().isEmpty) return 'First name is required';
              return null;
            },
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary),
            decoration: _profileInputDecoration('First Name'),
          ),
          const SizedBox(height: 14),

          // Last Name (Optional)
          TextFormField(
            controller: _lastNameController,
            enabled: _otpVerified,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _otpVerified ? _saveProfile() : null,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary),
            decoration: _profileInputDecoration('Last Name (Optional)'),
          ),
          const SizedBox(height: 28),

          // Verify / Save button
          _buildVerifyButton(),
        ],
      ),
    );
  }

  InputDecoration _profileInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
          fontSize: 15,
          color: AppColors.textHint,
          fontWeight: FontWeight.w400),
      filled: true,
      fillColor: _otpVerified ? AppColors.cardBackground : const Color(0xFFF5F5F5),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
      disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEEEEEE), width: 1.5)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.textPrimary, width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
    );
  }

  // ── Verify / Save Button ───────────────────────────────────────────────────

  Widget _buildVerifyButton() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        final isVerifying = auth.step == AuthStep.verifyingOTP;
        final isSaving = auth.step == AuthStep.savingProfile;
        final isLoading = isVerifying || isSaving;

        return SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : _otpVerified
                    ? _saveProfile
                    : () => _verifyOTP(_otpController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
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
                            AlwaysStoppedAnimation<Color>(Colors.white)))
                : const Text(
                    'Verify',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3),
                  ),
          ),
        );
      },
    );
  }
}
