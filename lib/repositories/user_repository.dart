import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';

/// Repository for user profile persistence and read operations.
class UserRepository {
  UserRepository({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  Future<void> createOrUpdateProfile(UserModel profile) async {
    final doc = _firestoreService.profileDocument(profile.id);
    final metadata = _firestoreService.buildMetadata(
      userId: profile.id,
      createdBy: profile.id,
      modifiedBy: profile.id,
    );

    await doc.set({
      'userId': profile.id,
      'name': profile.name,
      'email': profile.email,
      'phone': profile.phone,
      'photoUrl': profile.photoUrl,
      'premium': profile.premium,
      'language': profile.language,
      'theme': profile.theme,
      if (profile.lastLogin != null) 'lastLogin': profile.lastLogin!.toIso8601String(),
      ...metadata,
    }, SetOptions(merge: true));
  }

  Future<UserModel?> fetchProfile(String userId) async {
    final doc = await _firestoreService.profileDocument(userId).get();
    if (!doc.exists) {
      return null;
    }
    final data = doc.data()!;
    return UserModel.fromJson(data);
  }

  Stream<UserModel?> streamProfile(String userId) {
    return _firestoreService.profileDocument(userId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return UserModel.fromJson(snapshot.data()!);
    });
  }
}
