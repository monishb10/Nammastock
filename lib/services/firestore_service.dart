import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore boundary for document and collection helpers.
///
/// This service centralizes user-scoped collection paths and analytics-ready
/// metadata values used consistently across all repositories.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> userDocument(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  CollectionReference<Map<String, dynamic>> userCollection(String userId, String collectionName) {
    return userDocument(userId).collection(collectionName);
  }

  DocumentReference<Map<String, dynamic>> profileDocument(String userId) {
    return userDocument(userId).collection('profile').doc('info');
  }

  DocumentReference<Map<String, dynamic>> settingsDocument(String userId) {
    return userDocument(userId).collection('settings').doc('preferences');
  }

  Map<String, dynamic> buildMetadata({
    required String userId,
    required String createdBy,
    required String modifiedBy,
    bool isDeleted = false,
  }) {
    return {
      'createdAt': Timestamp.now(),
      'updatedAt': Timestamp.now(),
      'createdBy': createdBy,
      'modifiedBy': modifiedBy,
      'userId': userId,
      'isDeleted': isDeleted,
      'device': Platform.operatingSystem,
      'appVersion': Platform.version,
    };
  }
}
