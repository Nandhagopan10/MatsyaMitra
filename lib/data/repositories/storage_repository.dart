import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import '../../core/config/supabase_config.dart';

/// Storage Repository
///
/// Handles all file storage operations including:
/// - Uploading catch photos
/// - Generating signed URLs
/// - Deleting photos
class StorageRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;
  static const String _bucketName = 'catch-photos';

  /// Upload a catch photo to storage
  ///
  /// Returns the storage path on success
  Future<String?> uploadCatchPhoto({
    required String catchId,
    required File imageFile,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'catch_$timestamp$extension';

      // Storage path: user_id/catch_id/filename
      final storagePath = '$userId/$catchId/$fileName';

      // Upload file
      await _supabase.storage
          .from(_bucketName)
          .upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      debugPrint('[StorageRepository] Photo uploaded: $storagePath');
      return storagePath;
    } catch (e) {
      debugPrint('[StorageRepository] Error uploading photo: $e');
      return null;
    }
  }

  /// Get signed URL for a photo
  ///
  /// URL expires after [expiresIn] seconds (default: 1 hour)
  Future<String?> getPhotoUrl(
    String storagePath, {
    int expiresIn = 3600,
  }) async {
    try {
      final signedUrl = await _supabase.storage
          .from(_bucketName)
          .createSignedUrl(storagePath, expiresIn);

      return signedUrl;
    } catch (e) {
      debugPrint('[StorageRepository] Error getting photo URL: $e');
      return null;
    }
  }

  /// Download photo bytes
  Future<List<int>?> downloadPhoto(String storagePath) async {
    try {
      final bytes = await _supabase.storage
          .from(_bucketName)
          .download(storagePath);

      return bytes;
    } catch (e) {
      debugPrint('[StorageRepository] Error downloading photo: $e');
      return null;
    }
  }

  /// Delete a photo from storage
  Future<bool> deletePhoto(String storagePath) async {
    try {
      await _supabase.storage.from(_bucketName).remove([storagePath]);

      debugPrint('[StorageRepository] Photo deleted: $storagePath');
      return true;
    } catch (e) {
      debugPrint('[StorageRepository] Error deleting photo: $e');
      return false;
    }
  }

  /// Upload multiple photos
  Future<List<String>> uploadMultiplePhotos({
    required String catchId,
    required List<File> imageFiles,
  }) async {
    final uploadedPaths = <String>[];

    for (final file in imageFiles) {
      final filePath = await uploadCatchPhoto(
        catchId: catchId,
        imageFile: file,
      );

      if (filePath != null) {
        uploadedPaths.add(filePath);
      }
    }

    return uploadedPaths;
  }
}
