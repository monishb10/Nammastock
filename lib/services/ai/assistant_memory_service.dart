import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/assistant_memory.dart';
import '../firestore_service.dart';

class AssistantMemoryService {
  AssistantMemoryService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final FirestoreService _firestoreService = FirestoreService();

  String get _userId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestoreService.userCollection(_userId, 'assistant_memory');

  Future<List<AssistantMemory>> getMemories() async {
    final snapshot = await _collection.orderBy('updatedAt', descending: true).limit(30).get();
    return snapshot.docs.map(AssistantMemory.fromDocument).where((memory) => memory.key.isNotEmpty && memory.value.isNotEmpty).toList();
  }

  Future<String> getContext() async {
    final memories = await getMemories();
    return memories.map((memory) => '${memory.key}=${memory.value}').join('; ');
  }

  Future<void> saveMemory({required String key, required String value, double confidence = 0.85}) async {
    final normalizedKey = key.trim().toLowerCase();
    final normalizedValue = value.trim();
    if (normalizedKey.isEmpty || normalizedValue.isEmpty || confidence < 0.75) {
      return;
    }

    final existing = await _collection.where('key', isEqualTo: normalizedKey).limit(1).get();
    final now = DateTime.now();
    final memory = AssistantMemory(
      id: existing.docs.isEmpty ? _collection.doc().id : existing.docs.first.id,
      key: normalizedKey,
      value: normalizedValue,
      confidence: confidence,
      createdAt: existing.docs.isEmpty
          ? now
          : AssistantMemory.fromDocument(existing.docs.first).createdAt,
      updatedAt: now,
    );
    await _collection.doc(memory.id).set(memory.toJson());
  }

  Future<void> updateMemory({required String key, required String value, double confidence = 0.9}) {
    return saveMemory(key: key, value: value, confidence: confidence);
  }

  Future<void> deleteMemory(String key) async {
    final snapshot = await _collection.where('key', isEqualTo: key.trim().toLowerCase()).get();
    if (snapshot.docs.isEmpty) {
      return;
    }
    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
  }

  Future<void> deleteAllMemories() async {
    final snapshot = await _collection.get();
    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }
    await batch.commit();
  }
}
