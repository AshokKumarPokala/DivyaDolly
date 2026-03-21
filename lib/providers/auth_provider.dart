import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/mock_config.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// Represents which step of the auth flow we're on.
enum AuthStep {
  idle,
  sendingOTP,
  otpSent,
  verifyingOTP,
  savingProfile,
  authenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  // Lazily instantiated so Firebase.instance is never touched in mock mode.
  AuthService? _authServiceInstance;
  AuthService get _authService => _authServiceInstance ??= AuthService();

  // ── State ─────────────────────────────────────────────────────────────────

  AuthStep _step = AuthStep.idle;
  UserModel? _user;
  String? _errorMessage;
  String? _verificationId;
  // ignore: unused_field
  int? _resendToken;
  bool _isProfileComplete = false;

  // ── Getters ───────────────────────────────────────────────────────────────

  AuthStep get step => _step;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading =>
      _step == AuthStep.sendingOTP ||
      _step == AuthStep.verifyingOTP ||
      _step == AuthStep.savingProfile;
  bool get isProfileComplete => _isProfileComplete;
  bool get isAuthenticated => _step == AuthStep.authenticated;

  // ── Mock state ────────────────────────────────────────────────────────────
  String? _mockPhone;

  // ── Auth State Stream ─────────────────────────────────────────────────────

  Future<void> init() async {
    if (kMockAuth) {
      _step = AuthStep.idle;
      notifyListeners();
      return;
    }

    final firebaseUser = _authService.currentFirebaseUser;
    if (firebaseUser == null) {
      _step = AuthStep.idle;
      notifyListeners();
      return;
    }

    final profileDone = await _authService.isProfileComplete();
    if (profileDone) {
      _user = await _authService.getCurrentUser();
      _isProfileComplete = true;
      _step = AuthStep.authenticated;
    } else {
      // Signed in but profile not set → go to profile screen
      _step = AuthStep.otpSent; // triggers navigator to ProfileSetup
      _isProfileComplete = false;
    }
    notifyListeners();
  }

  // ── OTP Flow ─────────────────────────────────────────────────────────────

  /// Step 1: Send OTP.
  Future<void> sendOTP(String phoneNumber) async {
    _setStep(AuthStep.sendingOTP);
    _clearError();

    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 800));
      _mockPhone = '+91$phoneNumber';
      _verificationId = 'mock-verification-id';
      _setStep(AuthStep.otpSent);
      return;
    }

    await _authService.sendOTP(
      phoneNumber: '+91$phoneNumber',
      onCodeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        _setStep(AuthStep.otpSent);
      },
      onError: (error) {
        _errorMessage = error;
        _setStep(AuthStep.error);
      },
    );
  }

  /// Step 2: Verify OTP.
  Future<bool> verifyOTP(String otp) async {
    if (_verificationId == null) {
      _errorMessage = 'Session expired. Please request a new OTP.';
      _setStep(AuthStep.error);
      return false;
    }

    _setStep(AuthStep.verifyingOTP);
    _clearError();

    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (otp != '1234') {
        _errorMessage = 'Invalid OTP. Use 1234 in dev mode.';
        _setStep(AuthStep.error);
        return false;
      }
      // Profile not yet saved → navigate to profile setup
      _isProfileComplete = false;
      _setStep(AuthStep.otpSent);
      return true;
    }

    try {
      await _authService.verifyOTP(
        verificationId: _verificationId!,
        otp: otp,
      );

      final profileDone = await _authService.isProfileComplete();
      _isProfileComplete = profileDone;

      if (profileDone) {
        _user = await _authService.getCurrentUser();
        _setStep(AuthStep.authenticated);
      } else {
        _setStep(AuthStep.otpSent); // navigate to profile setup
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.code == 'invalid-verification-code'
          ? 'Invalid OTP. Please check and try again.'
          : e.message ?? 'Verification failed. Please try again.';
      _setStep(AuthStep.error);
      return false;
    }
  }

  /// Step 3: Save profile.
  Future<bool> saveProfile({
    required String firstName,
    required String lastName,
  }) async {
    _setStep(AuthStep.savingProfile);
    _clearError();

    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 600));
      const adminPhone = '+918328093378';
      final isAdmin = _mockPhone == adminPhone;
      _user = UserModel(
        id: isAdmin ? 'mock-admin-001' : 'mock-user-001',
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        phoneNumber: _mockPhone ?? '+910000000000',
        createdAt: DateTime.now(),
        role: isAdmin ? 'admin' : 'user',
      );
      _isProfileComplete = true;
      _setStep(AuthStep.authenticated);
      return true;
    }

    try {
      _user = await _authService.saveUserProfile(
        firstName: firstName,
        lastName: lastName,
      );
      _isProfileComplete = true;
      _setStep(AuthStep.authenticated);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save profile. Please try again.';
      _setStep(AuthStep.error);
      return false;
    }
  }

  // ── Resend OTP ────────────────────────────────────────────────────────────

  Future<void> resendOTP(String phoneNumber) async {
    await sendOTP(phoneNumber);
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    if (!kMockAuth) await _authService.signOut();
    _user = null;
    _verificationId = null;
    _mockPhone = null;
    _isProfileComplete = false;
    _setStep(AuthStep.idle);
  }

  // ── Delete Account ────────────────────────────────────────────────────────

  Future<void> deleteAccount() async {
    await _authService.deleteAccount();
    _user = null;
    _verificationId = null;
    _isProfileComplete = false;
    _setStep(AuthStep.idle);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _setStep(AuthStep step) {
    _step = step;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    if (_step == AuthStep.error) _step = AuthStep.idle;
    notifyListeners();
  }
}
