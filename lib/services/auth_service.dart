import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Handles all Firebase Phone Authentication and Firestore user operations.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Stream ──────────────────────────────────────────────────────────────────

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  // ── OTP Flow ────────────────────────────────────────────────────────────────

  /// Sends OTP to the given phone number (+91XXXXXXXXXX).
  Future<void> sendOTP({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String error) onError,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),

        // Auto-retrieval (Android SMS permission)
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },

        verificationFailed: (FirebaseAuthException e) {
          String message;
          switch (e.code) {
            case 'invalid-phone-number':
              message = 'Invalid phone number. Please check and try again.';
              break;
            case 'too-many-requests':
              message = 'Too many attempts. Please try again later.';
              break;
            case 'network-request-failed':
              message = 'Network error. Please check your connection.';
              break;
            default:
              message = e.message ?? 'Something went wrong. Please try again.';
          }
          onError(message);
        },

        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          // Timeout reached; user must enter OTP manually – no action needed.
        },
      );
    } catch (e) {
      onError('Failed to send OTP. Please try again.');
    }
  }

  /// Verifies the 6-digit OTP entered by the user.
  Future<UserCredential> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otp,
    );
    return await _auth.signInWithCredential(credential);
  }

  // ── Firestore User ───────────────────────────────────────────────────────────

  /// Returns true if the signed-in user has completed their profile.
  Future<bool> isProfileComplete() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return false;

    final data = doc.data()!;
    final firstName = (data['firstName'] ?? '').toString().trim();
    return firstName.isNotEmpty;
  }

  /// Fetches the current user's profile from Firestore.
  Future<UserModel?> getCurrentUser() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;

    return UserModel.fromFirestore(doc);
  }

  /// Creates or updates the user profile in Firestore.
  Future<UserModel> saveUserProfile({
    required String firstName,
    required String lastName,
  }) async {
    final firebaseUser = _auth.currentUser!;
    final uid = firebaseUser.uid;
    final phone = firebaseUser.phoneNumber ?? '';

    final user = UserModel(
      id: uid,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      phoneNumber: phone,
      createdAt: DateTime.now(),
    );

    await _db.collection('users').doc(uid).set(
          user.toFirestore(),
          SetOptions(merge: true),
        );

    return user;
  }

  // ── Sign Out ─────────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ── Delete Account ───────────────────────────────────────────────────────────

  Future<void> deleteAccount() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _db.collection('users').doc(uid).delete();
      await _auth.currentUser?.delete();
    }
  }
}
