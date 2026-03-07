# Supabase Storage Setup Guide

Complete guide for configuring Supabase Storage for catch photos with Flutter integration.

## Overview

This guide covers:
- Creating the `catch-photos` storage bucket
- Applying Row Level Security (RLS) policies
- Integrating with Flutter app
- Uploading, downloading, and deleting photos

---

## Step 1: Create Storage Bucket

### Option A: Automated Setup (Recommended)

```bash
python setup_storage_bucket.py
```

This will:
- Create the `catch-photos` bucket via API
- Configure file size limits (5MB)
- Set allowed MIME types (JPEG, PNG, WebP)
- Verify bucket creation

### Option B: Manual Setup

1. Go to [Supabase Storage Dashboard](https://supabase.com/dashboard/project/pdtmukcdndsbzxlwhxcy/storage/buckets)

2. Click **"New bucket"**

3. Configure:
   - **Name:** `catch-photos`
   - **Public bucket:** OFF (unchecked)
   - **File size limit:** 5 MB
   - **Allowed MIME types:** `image/jpeg`, `image/png`, `image/webp`

4. Click **"Create bucket"**

---

## Step 2: Apply Storage Policies

Run the migration script to apply RLS policies:

```bash
python deploy_database.py
```

This applies `supabase/migrations/002_storage_policies.sql` which includes:

### Policies Created

1. **Upload Policy:** Users can upload to their own folder
2. **Read Policy:** Users can view their own photos
3. **Delete Policy:** Users can delete their own photos
4. **Update Policy:** Users can update their own photos

### File Path Structure

```
catch-photos/
  └── {user_id}/
      └── {catch_id}/
          ├── photo1.jpg
          ├── photo2.png
          └── photo3.webp
```

---

## Step 3: Flutter Integration

### Add Dependencies

```yaml
# pubspec.yaml
dependencies:
  supabase_flutter: ^2.0.0
  image_picker: ^1.0.0
  path: ^1.8.0
```

### Upload Photo Example

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path/path.dart' as path;

class CatchPhotoService {
  final _supabase = Supabase.instance.client;
  
  /// Upload a catch photo to Supabase Storage
  /// Returns the storage path on success
  Future<String?> uploadCatchPhoto({
    required String catchId,
    required File imageFile,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }
      
      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'catch_${timestamp}${extension}';
      
      // Storage path: user_id/catch_id/filename
      final storagePath = '$userId/$catchId/$fileName';
      
      // Upload file
      await _supabase.storage
          .from('catch-photos')
          .upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );
      
      print('Photo uploaded successfully: $storagePath');
      return storagePath;
      
    } catch (e) {
      print('Error uploading photo: $e');
      return null;
    }
  }
  
  /// Pick image from gallery and upload
  Future<String?> pickAndUploadPhoto(String catchId) async {
    try {
      // Pick image
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image == null) return null;
      
      // Upload to storage
      final storagePath = await uploadCatchPhoto(
        catchId: catchId,
        imageFile: File(image.path),
      );
      
      return storagePath;
      
    } catch (e) {
      print('Error picking/uploading photo: $e');
      return null;
    }
  }
  
  /// Get public URL for a photo (signed URL)
  Future<String?> getPhotoUrl(String storagePath) async {
    try {
      final signedUrl = await _supabase.storage
          .from('catch-photos')
          .createSignedUrl(storagePath, 3600); // 1 hour expiry
      
      return signedUrl;
      
    } catch (e) {
      print('Error getting photo URL: $e');
      return null;
    }
  }
  
  /// Download photo to local device
  Future<Uint8List?> downloadPhoto(String storagePath) async {
    try {
      final bytes = await _supabase.storage
          .from('catch-photos')
          .download(storagePath);
      
      return bytes;
      
    } catch (e) {
      print('Error downloading photo: $e');
      return null;
    }
  }
  
  /// Delete a photo from storage
  Future<bool> deletePhoto(String storagePath) async {
    try {
      await _supabase.storage
          .from('catch-photos')
          .remove([storagePath]);
      
      print('Photo deleted: $storagePath');
      return true;
      
    } catch (e) {
      print('Error deleting photo: $e');
      return false;
    }
  }
  
  /// Upload multiple photos for a catch
  Future<List<String>> uploadMultiplePhotos({
    required String catchId,
    required List<File> imageFiles,
  }) async {
    final uploadedPaths = <String>[];
    
    for (final file in imageFiles) {
      final path = await uploadCatchPhoto(
        catchId: catchId,
        imageFile: file,
      );
      
      if (path != null) {
        uploadedPaths.add(path);
      }
    }
    
    return uploadedPaths;
  }
}
```

### Save Photo URL to Database

```dart
/// Log a catch with photo
Future<void> logCatchWithPhoto({
  required String zoneId,
  required String species,
  required double weight,
  required File photoFile,
}) async {
  try {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');
    
    // 1. Insert catch log
    final catchData = await _supabase
        .from('catch_logs')
        .insert({
          'user_id': userId,
          'zone_id': zoneId,
          'species': species,
          'weight': weight,
          'timestamp': DateTime.now().toIso8601String(),
        })
        .select()
        .single();
    
    final catchId = catchData['id'];
    
    // 2. Upload photo
    final photoService = CatchPhotoService();
    final storagePath = await photoService.uploadCatchPhoto(
      catchId: catchId,
      imageFile: photoFile,
    );
    
    if (storagePath == null) {
      throw Exception('Failed to upload photo');
    }
    
    // 3. Update catch log with photo URL
    await _supabase
        .from('catch_logs')
        .update({'photo_url': storagePath})
        .eq('id', catchId);
    
    print('Catch logged with photo: $catchId');
    
  } catch (e) {
    print('Error logging catch with photo: $e');
    rethrow;
  }
}
```

### Display Photo in UI

```dart
import 'package:flutter/material.dart';

class CatchPhotoWidget extends StatefulWidget {
  final String storagePath;
  
  const CatchPhotoWidget({
    Key? key,
    required this.storagePath,
  }) : super(key: key);
  
  @override
  State<CatchPhotoWidget> createState() => _CatchPhotoWidgetState();
}

class _CatchPhotoWidgetState extends State<CatchPhotoWidget> {
  String? _photoUrl;
  bool _loading = true;
  
  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }
  
  Future<void> _loadPhoto() async {
    final service = CatchPhotoService();
    final url = await service.getPhotoUrl(widget.storagePath);
    
    setState(() {
      _photoUrl = url;
      _loading = false;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_photoUrl == null) {
      return const Icon(Icons.error);
    }
    
    return Image.network(
      _photoUrl!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.broken_image);
      },
    );
  }
}

// Usage
CatchPhotoWidget(storagePath: 'user_id/catch_id/photo.jpg')
```

---

## Step 4: Testing

### Test Upload

```dart
// In your Flutter app
final service = CatchPhotoService();

// Pick and upload
final storagePath = await service.pickAndUploadPhoto('catch_123');

if (storagePath != null) {
  print('Upload successful: $storagePath');
  
  // Save to database
  await supabase
      .from('catch_logs')
      .update({'photo_url': storagePath})
      .eq('id', 'catch_123');
}
```

### Test Download

```dart
final bytes = await service.downloadPhoto('user_id/catch_id/photo.jpg');

if (bytes != null) {
  // Display image
  Image.memory(bytes);
}
```

### Test Delete

```dart
final success = await service.deletePhoto('user_id/catch_id/photo.jpg');

if (success) {
  print('Photo deleted');
}
```

---

## Security Features

### RLS Policies Enforce:

1. **User Isolation:** Users can only access their own photos
2. **Path Validation:** Storage path must start with user's ID
3. **Authentication Required:** All operations require valid auth token
4. **File Type Restrictions:** Only images allowed (JPEG, PNG, WebP)
5. **Size Limits:** Maximum 5MB per file

### Testing Security

Try accessing another user's photo (should fail):

```dart
// This will fail if the photo belongs to another user
final url = await service.getPhotoUrl('other_user_id/catch_id/photo.jpg');
// Returns error: "Permission denied"
```

---

## Database Schema

### CatchLogs Table Updates

```sql
-- Single photo
photo_url TEXT

-- Multiple photos
photo_urls TEXT[]
```

### Usage Examples

```dart
// Single photo
await supabase
    .from('catch_logs')
    .update({'photo_url': 'user_id/catch_id/photo.jpg'})
    .eq('id', catchId);

// Multiple photos
await supabase
    .from('catch_logs')
    .update({
      'photo_urls': [
        'user_id/catch_id/photo1.jpg',
        'user_id/catch_id/photo2.jpg',
      ]
    })
    .eq('id', catchId);
```

---

## Troubleshooting

### Upload Fails

**Error:** "Permission denied"
- Check user is authenticated
- Verify storage path starts with user ID
- Ensure bucket policies are applied

**Error:** "File too large"
- Check file size < 5MB
- Compress image before upload

### Cannot View Photo

**Error:** "Object not found"
- Verify storage path is correct
- Check photo was uploaded successfully

**Error:** "Signed URL expired"
- Generate new signed URL (default: 1 hour)

### RLS Policy Issues

```sql
-- Check if policies exist
SELECT * FROM pg_policies 
WHERE tablename = 'objects' 
AND schemaname = 'storage';

-- Verify bucket configuration
SELECT * FROM storage.buckets 
WHERE id = 'catch-photos';
```

---

## Performance Optimization

### Image Compression

```dart
import 'package:image/image.dart' as img;

Future<File> compressImage(File file) async {
  final bytes = await file.readAsBytes();
  final image = img.decodeImage(bytes);
  
  if (image == null) return file;
  
  // Resize if too large
  final resized = img.copyResize(
    image,
    width: image.width > 1920 ? 1920 : null,
  );
  
  // Compress
  final compressed = img.encodeJpg(resized, quality: 85);
  
  // Save to temp file
  final tempFile = File('${file.path}_compressed.jpg');
  await tempFile.writeAsBytes(compressed);
  
  return tempFile;
}
```

### Caching

```dart
// Cache signed URLs
final _urlCache = <String, String>{};

Future<String?> getCachedPhotoUrl(String storagePath) async {
  if (_urlCache.containsKey(storagePath)) {
    return _urlCache[storagePath];
  }
  
  final url = await getPhotoUrl(storagePath);
  if (url != null) {
    _urlCache[storagePath] = url;
  }
  
  return url;
}
```

---

## Next Steps

1. ✅ Create storage bucket
2. ✅ Apply RLS policies
3. ✅ Integrate Flutter code
4. 🔄 Test upload/download
5. 🔄 Deploy to production

---

## Files Created

- [002_storage_policies.sql](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/supabase/migrations/002_storage_policies.sql) - RLS policies
- [setup_storage_bucket.py](file:///e:/Fishing%20ai%20-%20Copy/matsyamitra/setup_storage_bucket.py) - Bucket creation script
- This guide - Flutter integration examples

---

**Setup Date:** 2026-02-15  
**Bucket Name:** catch-photos  
**Status:** Ready to Deploy
