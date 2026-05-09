import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with Google using Firebase popup (no client ID needed for web)
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();
      final UserCredential userCredential =
          await _auth.signInWithPopup(googleProvider);

      // Create or update user document in Firestore
      if (userCredential.user != null) {
        final userDoc =
            _firestore.collection('users').doc(userCredential.user!.uid);
        final docSnapshot = await userDoc.get();

        if (!docSnapshot.exists) {
          await userDoc.set({
            'email': userCredential.user!.email ?? '',
            'displayName': userCredential.user!.displayName ?? '',
            'role': '', // Will be set on role selection screen
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential.user;
    } catch (e) {
      // ignore: avoid_print
      print('Error signing in with Google: $e');
      return null;
    }
  }

  /// Send OTP to phone number
  Future<String?> verifyPhoneNumber(String phoneNumber) async {
    try {
      RecaptchaVerifier? verifier;
      if (kIsWeb) {
        verifier = RecaptchaVerifier(
          auth: FirebaseAuthPlatform.instance,
          size: RecaptchaVerifierSize.compact,
          theme: RecaptchaVerifierTheme.light,
        );
      }
      final confirmationResult = await _auth.signInWithPhoneNumber(phoneNumber, verifier);
      // Store the confirmation result for later use
      _lastConfirmationResult = confirmationResult;
      return null; // Success, no error
    } catch (e) {
      return e.toString();
    }
  }

  ConfirmationResult? _lastConfirmationResult;

  /// Confirm OTP and sign in
  Future<User?> confirmOTP(String otp) async {
    try {
      if (_lastConfirmationResult == null) {
        throw Exception('No phone verification in progress');
      }

      final UserCredential userCredential =
          await _lastConfirmationResult!.confirm(otp);

      // Create or update user document in Firestore
      if (userCredential.user != null) {
        final userDoc =
            _firestore.collection('users').doc(userCredential.user!.uid);
        final docSnapshot = await userDoc.get();

        if (!docSnapshot.exists) {
          await userDoc.set({
            'phone': userCredential.user!.phoneNumber ?? '',
            'displayName': '',
            'role': '', // Will be set on role selection screen
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential.user;
    } catch (e) {
      // ignore: avoid_print
      print('Error confirming OTP: $e');
      return null;
    }
  }

  Future<String?> getUserRole() async {
    final user = currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return doc.data()?['role'] as String?;
    }
    return null;
  }

  Future<void> setUserRole(String role) async {
    final user = currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).set({
      'role': role,
    }, SetOptions(merge: true));
  }

  /// Sign in anonymously as a guest
  Future<User?> signInAsGuest(String name) async {
    try {
      final UserCredential userCredential = await _auth.signInAnonymously();

      if (userCredential.user != null) {
        final userDoc =
            _firestore.collection('users').doc(userCredential.user!.uid);
        
        await userDoc.set({
          'displayName': name,
          'role': 'customer', // Guests default to customer role
          'isGuest': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return userCredential.user;
    } catch (e) {
      // ignore: avoid_print
      print('Error signing in as guest: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
