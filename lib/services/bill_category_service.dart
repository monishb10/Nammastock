import 'package:firebase_auth/firebase_auth.dart';

import '../models/bill_category_model.dart';
import '../repositories/bill_category_repository.dart';

class BillCategoryService {
  BillCategoryService({BillCategoryRepository? repository}) : _repository = repository ?? BillCategoryRepository();

  final BillCategoryRepository _repository;

  String get _userId {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return userId;
  }

  String get currentUserId => _userId;

  Future<List<BillCategoryModel>> getCategories() {
    return _repository.getCategories(_userId);
  }

  Future<void> createCategory(BillCategoryModel category) {
    return _repository.createCategory(_userId, category);
  }

  Future<void> updateCategory(BillCategoryModel category) {
    return _repository.updateCategory(_userId, category);
  }

  Future<void> deleteCategory(String categoryId) {
    return _repository.deleteCategory(_userId, categoryId);
  }
}
