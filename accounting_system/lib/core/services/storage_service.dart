import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  StorageService._();

  static final _storage = Supabase.instance.client.storage;
  static const _bucketName = 'company_settings';

  /// Uploads a file (Mobile/Desktop) or bytes (Web) to Supabase Storage.
  /// Returns the public URL of the uploaded image.
  static Future<String?> uploadImage({
    required String fileName,
    Uint8List? bytes,
    File? file,
  }) async {
    try {
      final path = 'images/\${DateTime.now().millisecondsSinceEpoch}_\$fileName';
      
      if (kIsWeb && bytes != null) {
        await _storage.from(_bucketName).uploadBinary(path, bytes);
      } else if (file != null) {
        await _storage.from(_bucketName).upload(path, file);
      } else {
        return null;
      }

      return _storage.from(_bucketName).getPublicUrl(path);
    } catch (e) {
      debugPrint('Error uploading image: \$e');
      return null;
    }
  }
}
