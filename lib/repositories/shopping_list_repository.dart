import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/shopping_list.dart';
import '../services/firestore_service.dart';

class ShoppingListRepository {
  ShoppingListRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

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
      _firestoreService.userCollection(_userId, 'my_lists');

  Query<Map<String, dynamic>> get _userQuery =>
      _collection.orderBy('createdAt', descending: true);

  Future<List<ShoppingListModel>> fetchLists() async {
    final snapshot = await _userQuery.get();
    return snapshot.docs.map((doc) => _fromDocument(doc)).toList();
  }

  Stream<List<ShoppingListModel>> streamLists() {
    return _userQuery.snapshots().map((snapshot) => snapshot.docs.map(_fromDocument).toList());
  }

  Future<void> createList(ShoppingListModel list) async {
    final normalizedItemDetails = list.itemDetails
        .map((item) => _normalizeItemDetail(item))
        .toList();

    final batch = _firestore.batch();
    final listRef = _collection.doc(list.id);
    batch.set(listRef, {
      'listId': list.id,
      'id': list.id,
      'title': list.title,
      'items': list.items,
      'itemDetails': normalizedItemDetails,
      'categoryId': list.categoryId,
      'categoryName': list.categoryName,
      'createdAt': Timestamp.fromDate(list.createdAt),
      'createdDate': list.createdDate,
      'createdTime': list.createdTime,
      'totalProducts': list.totalProducts,
      'totalItemCount': list.totalProducts,
      'userId': list.userId,
      'ownerUid': list.userId,
      'timestamp': Timestamp.fromDate(list.createdAt),
      'updatedAt': Timestamp.fromDate(list.updatedAt ?? list.createdAt),
    });

    final itemsRef = listRef.collection('shopping_items');
    for (final item in list.itemDetails) {
      final itemDoc = itemsRef.doc();
      batch.set(itemDoc, {
        'productName': item['productName'] as String? ?? '',
        'quantity': item['quantity'] as int? ?? 0,
        'unit': item['unit'] as String? ?? '',
        'notes': item['notes'] as String? ?? '',
      });
    }

    await batch.commit();
  }

  Future<void> updateList(ShoppingListModel list) async {
    final normalizedItemDetails = list.itemDetails
        .map((item) => _normalizeItemDetail(item))
        .toList();

    await _collection.doc(list.id).update({
      'title': list.title,
      'items': list.items,
      'itemDetails': normalizedItemDetails,
      'categoryId': list.categoryId,
      'categoryName': list.categoryName,
      'createdDate': list.createdDate,
      'createdTime': list.createdTime,
      'totalProducts': list.totalProducts,
      'totalItemCount': list.totalProducts,
      'userId': list.userId,
      'ownerUid': list.userId,
      'timestamp': Timestamp.fromDate(list.updatedAt ?? DateTime.now()),
      'updatedAt': Timestamp.fromDate(list.updatedAt ?? DateTime.now()),
    });
  }

  Future<void> deleteList(String id) async {
    await _collection.doc(id).delete();
  }

  Future<ShoppingListModel?> fetchListById(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) {
      return null;
    }
    return _fromDocument(doc);
  }

  ShoppingListModel _fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItemDetails = (data['itemDetails'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final normalizedItemDetails = rawItemDetails.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final productName = (item['productName'] ?? (data['items'] as List<dynamic>? ?? [])[index] ?? '').toString();
      final unit = _normalizeUnit(item['unit']);
      final quantity = _normalizeQuantity(item['quantity']) ?? 1;
      final wholeQuantity = _normalizeQuantity(item['wholeQuantity']) ?? quantity;
      final fraction = _normalizeFraction(item['fraction']);

      return {
        'productName': productName,
        'quantity': unit == 'Kg' ? (wholeQuantity > 0 ? wholeQuantity : quantity) : quantity,
        'wholeQuantity': unit == 'Kg' ? wholeQuantity : null,
        'fraction': unit == 'Kg' && fraction != null ? fraction : '',
        'unit': unit,
        'notes': (item['notes'] ?? '').toString(),
      };
    }).toList();

    return ShoppingListModel(
      id: data['id'] as String? ?? doc.id,
      title: data['title'] as String? ?? '',
      items: (data['items'] as List<dynamic>? ?? []).map((item) => item.toString()).toList(),
      itemDetails: normalizedItemDetails,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      categoryId: data['categoryId'] as String?,
      categoryName: data['categoryName'] as String?,
      createdDate: data['createdDate'] as String? ?? '',
      createdTime: data['createdTime'] as String? ?? '',
      totalProducts: data['totalProducts'] as int? ?? (data['items'] as List<dynamic>? ?? []).length,
      userId: data['userId'] as String? ?? '',
    );
  }

  Map<String, dynamic> _normalizeItemDetail(Map<String, dynamic> item) {
    final unit = _normalizeUnit(item['unit']);
    final quantity = _normalizeQuantity(item['quantity']) ?? 1;
    final wholeQuantity = _normalizeQuantity(item['wholeQuantity']) ?? quantity;
    final fraction = _normalizeFraction(item['fraction']);

    return {
      'productName': (item['productName'] ?? '').toString(),
      'quantity': unit == 'Kg' ? (wholeQuantity > 0 ? wholeQuantity : quantity) : quantity,
      'wholeQuantity': unit == 'Kg' ? wholeQuantity : null,
      'fraction': unit == 'Kg' && fraction != null ? fraction : '',
      'unit': unit,
      'notes': (item['notes'] ?? '').toString(),
    };
  }

  int? _normalizeQuantity(Object? value) {
    if (value is int) {
      return value > 0 ? value : 1;
    }
    if (value is num) {
      return value > 0 ? value.toInt() : 1;
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed != null && parsed > 0 ? parsed : 1;
    }
    return 1;
  }

  String _normalizeUnit(Object? value) {
    final unit = (value ?? '').toString().trim();
    const allowed = ['Saram', 'Jar', 'Piece', 'Packet', 'Box', 'Bundle', 'Kg'];
    return allowed.contains(unit) ? unit : 'Piece';
  }

  String? _normalizeFraction(Object? value) {
    final fraction = (value ?? '').toString().trim();
    return ['1/4', '1/2', '3/4'].contains(fraction) ? fraction : null;
  }
}
