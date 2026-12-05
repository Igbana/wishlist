import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wishlist/models/wishlist.dart';
import 'package:wishlist/services/auth.dart';
//  keytool -list -v -alias androiddebugkey -keystore C:\Users\Igbana\.android\debug.keystore

class StoreServices {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  User? get user => AuthServices().currentUser;

  CollectionReference<Map<String, dynamic>> get _wishlistsRef =>
      _db.collection('wishlists');

  CollectionReference<Map<String, dynamic>> _itemsRef(String wishlistId) =>
      _wishlistsRef.doc(wishlistId).collection('items');

  CollectionReference<Map<String, dynamic>> _membersRef(String wishlistId) =>
      _wishlistsRef.doc(wishlistId).collection('members');

  CollectionReference<Map<String, dynamic>> _userWishlistsRef(String uid) =>
      _db.collection('users').doc(uid).collection('wishlists');

  Future<List<Wishlist>> fetchWishlists() async {
    final currentUser = user;
    if (currentUser == null) return [];
    final uid = currentUser.uid;

    final byId = <String, Wishlist>{};

    final ownedSnap = await _wishlistsRef
        .where('ownerId', isEqualTo: uid)
        .get();
    for (final doc in ownedSnap.docs) {
      byId[doc.id] = Wishlist.fromFirestore(doc);
    }

    final indexSnap = await _userWishlistsRef(uid).get();
    for (final refDoc in indexSnap.docs) {
      if (byId.containsKey(refDoc.id)) continue;
      try {
        final wishlistDoc = await _wishlistsRef.doc(refDoc.id).get();
        if (wishlistDoc.exists) {
          byId[wishlistDoc.id] = Wishlist.fromFirestore(wishlistDoc);
        }
      } on FirebaseException {
        // Ignore stale or inaccessible wishlist references.
      }
    }

    final list = byId.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  /// Ensures the signed-in user has at least one wishlist, syncing their
  /// per-user index and migrating any legacy `users/{uid}/items` docs when
  /// creating a fresh default "Personal" wishlist.
  Future<List<Wishlist>> ensureDefaultWishlist() async {
    final currentUser = user;
    if (currentUser == null) return [];
    final uid = currentUser.uid;

    final existing = await fetchWishlists();
    if (existing.isNotEmpty) {
      // Backfill missing /users/{uid}/wishlists/{id} index entries for owned wishlists.
      final indexSnap = await _userWishlistsRef(uid).get();
      final indexedIds = indexSnap.docs.map((d) => d.id).toSet();
      final missingIndex = existing
          .where((w) => w.ownerId == uid && !indexedIds.contains(w.id))
          .toList();
      if (missingIndex.isNotEmpty) {
        final batch = _db.batch();
        for (final w in missingIndex) {
          batch.set(_userWishlistsRef(uid).doc(w.id), {'name': w.name});
        }
        await batch.commit();
      }
      return existing;
    }

    final wishlistDoc = _wishlistsRef.doc();
    final batch = _db.batch();
    batch.set(wishlistDoc, {
      'name': 'Personal',
      'ownerId': uid,
      'type': WishlistType.personal.value,
      'created_at': FieldValue.serverTimestamp(),
    });
    batch.set(_membersRef(wishlistDoc.id).doc(uid), {'role': 'owner'});
    batch.set(_userWishlistsRef(uid).doc(wishlistDoc.id), {'name': 'Personal'});
    await batch.commit();

    // Copy any legacy items from /users/{uid}/items into the new Personal wishlist.
    final legacyItems = await _db
        .collection('users')
        .doc(uid)
        .collection('items')
        .get();
    if (legacyItems.docs.isNotEmpty) {
      var opCount = 0;
      var copyBatch = _db.batch();
      for (final legacyDoc in legacyItems.docs) {
        final data = legacyDoc.data();
        final rawTitle = (data['title'] as String?)?.trim() ?? '';
        final rawPrice = (data['price'] as String?)?.trim() ?? '';
        copyBatch.set(_itemsRef(wishlistDoc.id).doc(legacyDoc.id), {
          'title': rawTitle.isNotEmpty ? rawTitle : 'Untitled',
          'image': (data['image'] as String?) ?? '',
          'price': rawPrice.isNotEmpty ? rawPrice : '0',
          'link': (data['link'] as String?) ?? '',
          'description': (data['description'] as String?) ?? '',
        });
        opCount++;
        if (opCount >= 400) {
          await copyBatch.commit();
          copyBatch = _db.batch();
          opCount = 0;
        }
      }
      if (opCount > 0) {
        await copyBatch.commit();
      }
    }

    return fetchWishlists();
  }

  Future<String> createWishlist({
    required String name,
    WishlistType type = WishlistType.personal,
  }) async {
    final uid = user!.uid;
    final trimmed = name.trim();
    final wishlistDoc = _wishlistsRef.doc();

    final batch = _db.batch();
    batch.set(wishlistDoc, {
      'name': trimmed,
      'ownerId': uid,
      'type': type.value,
      'created_at': FieldValue.serverTimestamp(),
    });
    batch.set(_membersRef(wishlistDoc.id).doc(uid), {'role': 'owner'});
    batch.set(_userWishlistsRef(uid).doc(wishlistDoc.id), {'name': trimmed});
    await batch.commit();

    return wishlistDoc.id;
  }

  Future<void> renameWishlist({
    required String wishlistId,
    required String name,
  }) async {
    final uid = user!.uid;
    final trimmed = name.trim();
    final batch = _db.batch();
    batch.update(_wishlistsRef.doc(wishlistId), {'name': trimmed});
    batch.set(_userWishlistsRef(uid).doc(wishlistId), {'name': trimmed});
    await batch.commit();
  }

  Future<void> deleteWishlist(String wishlistId) async {
    final uid = user!.uid;
    final itemsSnap = await _itemsRef(wishlistId).get();
    final membersSnap = await _membersRef(wishlistId).get();

    final refsToDelete = <DocumentReference>[
      ...itemsSnap.docs.map((d) => d.reference),
      ...membersSnap.docs.map((d) => d.reference),
      _userWishlistsRef(uid).doc(wishlistId),
      _wishlistsRef.doc(wishlistId),
    ];

    for (var i = 0; i < refsToDelete.length; i += 400) {
      final batch = _db.batch();
      final chunk = refsToDelete.sublist(
        i,
        i + 400 > refsToDelete.length ? refsToDelete.length : i + 400,
      );
      for (final ref in chunk) {
        batch.delete(ref);
      }
      await batch.commit();
    }
  }

  Future<void> addItem({
    required String wishlistId,
    required String title,
    String? image,
    required String price,
    String? link,
    String? description,
  }) async {
    await _itemsRef(wishlistId).add({
      'title': title,
      'image': image ?? '',
      'price': price,
      'link': link ?? '',
      'description': description ?? '',
    });
  }

  Future<Map<String, dynamic>?> getItem({
    required String wishlistId,
    required String itemId,
  }) async {
    final doc = await _itemsRef(wishlistId).doc(itemId).get();
    return doc.data();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamWishlistItems(
    String wishlistId,
  ) {
    return _itemsRef(wishlistId).snapshots();
  }

  Future<void> updateItem({
    required String wishlistId,
    required String itemId,
    required Map<String, String> data,
  }) async {
    await _itemsRef(wishlistId).doc(itemId).update(data);
  }

  Future<void> deleteItem({
    required String wishlistId,
    required String itemId,
  }) async {
    await _itemsRef(wishlistId).doc(itemId).delete();
  }
}
