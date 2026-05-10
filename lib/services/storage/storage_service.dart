import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadUserAvatar({
    required String userId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) {
    return _uploadBytes(
      path:
          'users/$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$extension',
      bytes: bytes,
      contentType: 'image/$extension',
    );
  }

  Future<String> uploadFoodImage({
    required String franchiseId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) {
    return _uploadBytes(
      path:
          'franchises/$franchiseId/food_${DateTime.now().millisecondsSinceEpoch}.$extension',
      bytes: bytes,
      contentType: 'image/$extension',
    );
  }

  Future<String> uploadFranchiseLogo({
    required String franchiseId,
    required Uint8List bytes,
    String extension = 'png',
  }) {
    return _uploadBytes(
      path:
          'franchises/$franchiseId/logo_${DateTime.now().millisecondsSinceEpoch}.$extension',
      bytes: bytes,
      contentType: 'image/$extension',
    );
  }

  Future<String> uploadReviewImage({
    required String reviewId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) {
    return _uploadBytes(
      path:
          'reviews/$reviewId/${DateTime.now().millisecondsSinceEpoch}.$extension',
      bytes: bytes,
      contentType: 'image/$extension',
    );
  }

  Future<void> deleteImage(String storagePath) async {
    await _storage.ref(storagePath).delete();
  }

  Future<String> _uploadBytes({
    required String path,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final metadata = contentType == null
        ? null
        : SettableMetadata(contentType: contentType);
    final ref = _storage.ref(path);
    final task = ref.putData(bytes, metadata);
    await task.whenComplete(() {});
    return ref.getDownloadURL();
  }
}
