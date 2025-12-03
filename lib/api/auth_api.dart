import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'dtos/auth_dto.dart';

/// API layer for Firebase Authentication
/// Returns DTOs instead of Firebase types to isolate Firebase SDK
class AuthApi {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  GoogleSignIn? _googleSignIn;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream to listen to auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign up with email and password
  /// Returns UserDataDto instead of UserCredential
  Future<UserDataDto> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Update display name
    await userCredential.user?.updateDisplayName(displayName);

    final uid = userCredential.user?.uid ?? '';

    // Create user document in Firestore (schema mới)
    final now = FieldValue.serverTimestamp();
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'avatarUrl': null,
      'role': 'user', // Mặc định vai trò là user
      'level': 1,
      'xp': 0,
      'streak': 0,
      'longestStreak': 0,
      'lastActiveDate': now,
      'createdAt': now,
      'updatedAt': now,
      'savedLessons': [],
    });

    // Get user data and return as DTO
    final userDoc = await _firestore.collection('users').doc(uid).get();
    return UserDataDto.fromFirestore(userDoc);
  }

  /// Sign in with email and password
  /// Returns UserDataDto instead of UserCredential
  Future<UserDataDto> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = userCredential.user?.uid ?? '';

    // Get user data and return as DTO
    final userDoc = await _firestore.collection('users').doc(uid).get();
    return UserDataDto.fromFirestore(userDoc);
  }

  /// Sign in with Google
  /// Returns UserDataDto instead of UserCredential
  Future<UserDataDto> signInWithGoogle() async {
    UserCredential userCredential;

    if (kIsWeb) {
      // On Web: Use signInWithPopup
      final GoogleAuthProvider provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});
      userCredential = await _auth.signInWithPopup(provider);
    } else {
      // On Mobile: Use GoogleSignIn package
      _googleSignIn ??= GoogleSignIn();

      final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();

      if (googleUser == null) {
        throw Exception('User cancelled the sign-in');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      userCredential = await _auth.signInWithCredential(credential);
    }

    final uid = userCredential.user?.uid ?? '';

    // Check if user exists in Firestore
    final userDoc = await _firestore.collection('users').doc(uid).get();

    // If not exists, create new document (schema mới)
    if (!userDoc.exists) {
      final now = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': userCredential.user?.email,
        'displayName': userCredential.user?.displayName ?? '',
        'avatarUrl': userCredential.user?.photoURL,
        'role': 'user', // Mặc định vai trò là user
        'level': 1,
        'xp': 0,
        'streak': 0,
        'longestStreak': 0,
        'lastActiveDate': now,
        'createdAt': now,
        'updatedAt': now,
        'savedLessons': [],
      });

      // Reload user doc after creation
      final newUserDoc = await _firestore.collection('users').doc(uid).get();
      return UserDataDto.fromFirestore(newUserDoc);
    }

    return UserDataDto.fromFirestore(userDoc);
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleSignIn != null) {
      await _googleSignIn!.signOut();
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Change password for current user
  /// Requires current password for re-authentication
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('Không tìm thấy người dùng');
    }

    // Re-authenticate user with current password
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);

    // Update password
    await user.updatePassword(newPassword);
  }

  /// Get user data from Firestore
  /// Returns UserDataDto instead of DocumentSnapshot
  Future<UserDataDto> getUserData(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return UserDataDto.fromFirestore(doc);
  }

  // Update user data in Firestore
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }
}
