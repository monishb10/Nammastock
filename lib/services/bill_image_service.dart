import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/bill_image_model.dart';
import '../repositories/bill_image_repository.dart';
import 'cloudinary_service.dart';

class BillImageService {
  BillImageService({
    BillImageRepository? repository,
    CloudinaryService? cloudinaryService,
  })  : _repository = repository ?? BillImageRepository(),
        _cloudinaryService = cloudinaryService ?? CloudinaryService();

  final BillImageRepository _repository;
  final CloudinaryService _cloudinaryService;

  String get currentUserId {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return userId;
  }

  Future<String> uploadBillImage({
    required String categoryId,
    required File file,
  }) async {
    final userId = currentUserId;
    if (userId.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return _cloudinaryService.uploadImage(file: file);
  }

  Future<void> saveBillImage(String categoryId, BillImageModel image) async {
    final userId = currentUserId;
    await _repository.createImage(userId, categoryId, image);
  }

  Future<BillImageModel?> getLatestImageForCategory(String categoryId) async {
    return _repository.getLatestImage(currentUserId, categoryId);
  }

  Future<void> deleteImage(String categoryId, String imageId) async {
    await _repository.deleteImage(currentUserId, categoryId, imageId);
  }

  Stream<List<BillImageModel>> watchImages(String categoryId) {
    return _repository.streamImagesForCategory(currentUserId, categoryId);
  }
}
