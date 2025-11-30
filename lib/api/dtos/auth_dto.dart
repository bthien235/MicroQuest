import 'package:cloud_firestore/cloud_firestore.dart';

/// Data Transfer Object for user data from Firestore
/// Isolates Firebase types from business logic
class UserDataDto {
  final String uid;
  final String email;
  final String displayName;
  final String photoURL;
  final String role; // Vai trò của user (user/admin)
  final Map<String, dynamic> rawData;

  UserDataDto({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoURL,
    required this.role,
    required this.rawData,
  });

  /// Create DTO from Firestore DocumentSnapshot
  factory UserDataDto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserDataDto(
      uid: data['uid'] as String? ?? '',
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      photoURL: data['photoURL'] as String? ?? '',
      role: data['role'] as String? ?? 'user', // Mặc định là user
      rawData: data,
    );
  }

  /// Create DTO from raw data map
  factory UserDataDto.fromMap(Map<String, dynamic> data) {
    return UserDataDto(
      uid: data['uid'] as String? ?? '',
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      photoURL: data['photoURL'] as String? ?? '',
      role: data['role'] as String? ?? 'user', // Mặc định là user
      rawData: data,
    );
  }

  @override
  String toString() {
    return 'UserDataDto(uid: $uid, email: $email, displayName: $displayName, role: $role)';
  }
}

/// Data Transfer Object for Firebase UserCredential
/// Wraps authentication result without exposing Firebase types
class UserCredentialDto {
  final String uid;
  final String? email;
  final UserDataDto userData;

  UserCredentialDto({
    required this.uid,
    required this.email,
    required this.userData,
  });

  @override
  String toString() {
    return 'UserCredentialDto(uid: $uid, email: $email)';
  }
}
