import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage boundary for file upload and delete operations.
///
/// This service is intended to support bill images, profile uploads, and
/// future media assets without modifying existing UI layouts.
class StorageService {
  StorageService({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Reference _userStorageRef(String userId, String path) {
    return _storage.ref().child('users/$userId/$path');
  }

  Future<String> uploadFile({
    required String userId,
    required String path,
    required File file,
    String? contentType,
  }) async {
    final reference = _userStorageRef(userId, path);
    final metadata = SettableMetadata(contentType: contentType);
    final uploadTask = reference.putFile(file, metadata);
    final snapshot = await uploadTask.whenComplete(() {});
    return snapshot.ref.getDownloadURL();
  }

  Future<void> deleteFile({required String userId, required String path}) async {
    final reference = _userStorageRef(userId, path);
    await reference.delete();
  }

  Future<String> getDownloadUrl({required String userId, required String path}) async {
    final reference = _userStorageRef(userId, path);
    return reference.getDownloadURL();
  }
}
