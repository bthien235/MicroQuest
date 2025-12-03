import 'dart:io';
import 'dart:typed_data';
import '../api/storage_api.dart';
import '../core/errors/error_handler.dart';

/// Repository for storage operations
/// Contains business logic for file uploads
class StorageRepository {
  final StorageApi _storageApi;

  StorageRepository(this._storageApi);

  /// Upload user avatar from File (Mobile)
  /// Validates file and uploads to Firebase Storage
  Future<String> uploadUserAvatar(String uid, File imageFile) async {
    try {
      // Validate file exists
      if (!await imageFile.exists()) {
        throw Exception('File không tồn tại');
      }

      // Validate file size (max 5MB)
      final fileSize = await imageFile.length();
      if (fileSize > 5 * 1024 * 1024) {
        throw Exception('Kích thước file không được vượt quá 5MB');
      }

      // Upload and return URL
      return await _storageApi.uploadUserAvatar(uid, imageFile);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Upload user avatar from bytes (Web)
  /// Validates bytes and uploads to Firebase Storage
  Future<String> uploadUserAvatarFromBytes(String uid, Uint8List imageBytes, String fileName) async {
    try {
      // Validate file size (max 5MB)
      if (imageBytes.length > 5 * 1024 * 1024) {
        throw Exception('Kích thước file không được vượt quá 5MB');
      }

      // Upload and return URL
      return await _storageApi.uploadUserAvatarFromBytes(uid, imageBytes, fileName);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Delete user avatar
  Future<void> deleteUserAvatar(String avatarUrl) async {
    try {
      if (avatarUrl.isEmpty) {
        return;
      }
      await _storageApi.deleteUserAvatar(avatarUrl);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Upload lesson image
  Future<String> uploadLessonImage(String lessonId, File imageFile) async {
    try {
      if (!await imageFile.exists()) {
        throw Exception('File không tồn tại');
      }

      final fileSize = await imageFile.length();
      if (fileSize > 5 * 1024 * 1024) {
        throw Exception('Kích thước file không được vượt quá 5MB');
      }

      return await _storageApi.uploadLessonImage(lessonId, imageFile);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }
}
