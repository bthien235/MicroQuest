import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

/// API layer for Firebase Storage operations
/// Handles file uploads and downloads
class StorageApi {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload user avatar to Firebase Storage from File (Mobile)
  /// Returns download URL of uploaded image
  Future<String> uploadUserAvatar(String uid, File imageFile) async {
    try {
      // Create reference to storage location
      final ref = _storage.ref().child('avatars/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg');

      // Upload file
      final uploadTask = await ref.putFile(imageFile);

      // Get download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Lỗi upload ảnh: $e');
    }
  }

  /// Upload user avatar to Firebase Storage from bytes (Web)
  /// Returns download URL of uploaded image
  Future<String> uploadUserAvatarFromBytes(String uid, Uint8List imageBytes, String fileName) async {
    try {
      // Detect content type from magic bytes
      String contentType = 'image/jpeg';
      String extension = '.jpg';
      
      if (imageBytes.length >= 4) {
        // PNG: 89 50 4E 47
        if (imageBytes[0] == 0x89 && imageBytes[1] == 0x50 && imageBytes[2] == 0x4E && imageBytes[3] == 0x47) {
          contentType = 'image/png';
          extension = '.png';
        }
        // JPEG: FF D8 FF
        else if (imageBytes[0] == 0xFF && imageBytes[1] == 0xD8 && imageBytes[2] == 0xFF) {
          contentType = 'image/jpeg';
          extension = '.jpg';
        }
        // GIF: 47 49 46 38
        else if (imageBytes[0] == 0x47 && imageBytes[1] == 0x49 && imageBytes[2] == 0x46 && imageBytes[3] == 0x38) {
          contentType = 'image/gif';
          extension = '.gif';
        }
        // WebP: 52 49 46 46 ... 57 45 42 50
        else if (imageBytes.length > 11 && 
                 imageBytes[0] == 0x52 && imageBytes[1] == 0x49 && imageBytes[2] == 0x46 && imageBytes[3] == 0x46 &&
                 imageBytes[8] == 0x57 && imageBytes[9] == 0x45 && imageBytes[10] == 0x42 && imageBytes[11] == 0x50) {
          contentType = 'image/webp';
          extension = '.webp';
        }
      }
      
      final ref = _storage.ref().child('avatars/$uid/${DateTime.now().millisecondsSinceEpoch}$extension');

      // Upload bytes with correct metadata
      final metadata = SettableMetadata(
        contentType: contentType,
      );
      final uploadTask = await ref.putData(imageBytes, metadata);

      // Get download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Lỗi upload ảnh: $e');
    }
  }

  /// Delete user avatar from Firebase Storage
  Future<void> deleteUserAvatar(String avatarUrl) async {
    try {
      final ref = _storage.refFromURL(avatarUrl);
      await ref.delete();
    } catch (e) {
      // Ignore error if file doesn't exist
      if (!e.toString().contains('object-not-found')) {
        throw Exception('Lỗi xóa ảnh: $e');
      }
    }
  }

  /// Upload lesson image to Firebase Storage from File (Mobile)
  /// Returns download URL of uploaded image
  Future<String> uploadLessonImage(String lessonId, File imageFile) async {
    try {
      final ref = _storage.ref().child('lessons/$lessonId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      final uploadTask = await ref.putFile(imageFile);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Lỗi upload ảnh: $e');
    }
  }

  /// Upload lesson image to Firebase Storage from bytes (Web)
  /// Returns download URL of uploaded image
  Future<String> uploadLessonImageFromBytes(String lessonId, Uint8List imageBytes) async {
    try {
      String contentType = 'image/jpeg';
      String extension = '.jpg';
      
      if (imageBytes.length >= 4) {
        if (imageBytes[0] == 0x89 && imageBytes[1] == 0x50 && imageBytes[2] == 0x4E && imageBytes[3] == 0x47) {
          contentType = 'image/png';
          extension = '.png';
        } else if (imageBytes[0] == 0xFF && imageBytes[1] == 0xD8 && imageBytes[2] == 0xFF) {
          contentType = 'image/jpeg';
          extension = '.jpg';
        } else if (imageBytes[0] == 0x47 && imageBytes[1] == 0x49 && imageBytes[2] == 0x46 && imageBytes[3] == 0x38) {
          contentType = 'image/gif';
          extension = '.gif';
        } else if (imageBytes.length > 11 && 
                   imageBytes[0] == 0x52 && imageBytes[1] == 0x49 && imageBytes[2] == 0x46 && imageBytes[3] == 0x46 &&
                   imageBytes[8] == 0x57 && imageBytes[9] == 0x45 && imageBytes[10] == 0x42 && imageBytes[11] == 0x50) {
          contentType = 'image/webp';
          extension = '.webp';
        }
      }
      
      final ref = _storage.ref().child('lessons/$lessonId/${DateTime.now().millisecondsSinceEpoch}$extension');
      final metadata = SettableMetadata(contentType: contentType);
      final uploadTask = await ref.putData(imageBytes, metadata);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Lỗi upload ảnh: $e');
    }
  }
}
