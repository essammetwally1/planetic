// lib/core/services/subabase/supabase_service.dart
import 'dart:developer';
import 'dart:io' show File;
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();
  static const String _bucket = 'avatars';

  static SupabaseClient get _client => Supabase.instance.client;
  static String publicUrl(String uid, {String? version}) {
    final base = _client.storage.from(_bucket).getPublicUrl('$uid/profile.jpg');
    return version == null ? base : '$base?v=$version';
  }

  static Future<String?> uploadFile({
    required String uid,
    required File file,
  }) async {
    try {
      final path = '$uid/profile.jpg';

      await _client.storage
          .from(_bucket)
          .upload(
            path,
            file,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
              cacheControl: '3600',
            ),
          );

      // Return a URL that forces refresh in the UI
      return publicUrl(
        uid,
        version: DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (e) {
      return 'Failed to upload image';
    }
  }

  // static Future<String> uploadFile({
  //   required String uid,
  //   required File file,
  // }) async {
  //   final ext = p.extension(file.path).replaceFirst('.', '').toLowerCase();
  //   final path = '$uid.${ext.isEmpty ? 'jpg' : ext}';

  //   try {
  //     await _client.storage
  //         .from(_bucket)
  //         .upload(path, file, fileOptions: const FileOptions(upsert: true));
  //   } on StorageException catch (e) {
  //     // fallback if upsert not honored
  //     if ((e.statusCode == '409') ||
  //         e.message.toLowerCase().contains('exist')) {
  //       await _client.storage
  //           .from(_bucket)
  //           .update(path, file, fileOptions: const FileOptions());
  //     } else {
  //       rethrow;
  //     }
  //   }

  //   // PUBLIC bucket:
  //   log(
  //     'inside subabaseservice : ${_client.storage.from(_bucket).getPublicUrl(path).toString()}',
  //   );
  //   return _client.storage.from(_bucket).getPublicUrl(path);

  //   // PRIVATE bucket alternative:
  //   // return _client.storage.from(_bucket).createSignedUrl(path, 60 * 60 * 24);
  // }

  static Future<String> uploadBytes({
    required String uid,
    required Uint8List bytes,
    String fileExtension = 'jpg',
  }) async {
    final ext = (fileExtension.isEmpty ? 'jpg' : fileExtension).toLowerCase();
    final path = '$uid.$ext';

    try {
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
    } on StorageException catch (e) {
      if ((e.statusCode == '409') ||
          e.message.toLowerCase().contains('exist')) {
        await _client.storage
            .from(_bucket)
            .updateBinary(path, bytes, fileOptions: const FileOptions());
      } else {
        rethrow;
      }
    }

    return _client.storage.from(_bucket).getPublicUrl(path);
    // For PRIVATE:
    // return _client.storage.from(_bucket).createSignedUrl(path, 60 * 60 * 24);
  }

  static Future<void> delete({required String uid}) async {
    final paths = ['jpg', 'jpeg', 'png', 'webp'].map((e) => '$uid.$e').toList();
    try {
      await _client.storage.from(_bucket).remove(paths);
    } on StorageException {
      /* ignore */
    }
  }
}
