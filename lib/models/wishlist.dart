import 'package:cloud_firestore/cloud_firestore.dart';

enum WishlistType {
  personal('personal'),
  shared('shared');

  const WishlistType(this.value);
  final String value;

  static WishlistType fromString(String? raw) {
    return WishlistType.values.firstWhere(
      (t) => t.value == raw,
      orElse: () => WishlistType.personal,
    );
  }
}

class Wishlist {
  final String id;
  final String name;
  final String ownerId;
  final WishlistType type;
  final DateTime createdAt;

  const Wishlist({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.type,
    required this.createdAt,
  });

  factory Wishlist.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawCreatedAt = data['created_at'];
    return Wishlist(
      id: doc.id,
      name: (data['name'] as String?)?.trim().isNotEmpty == true
          ? data['name'] as String
          : 'Untitled Wishlist',
      ownerId: data['ownerId'] as String? ?? '',
      type: WishlistType.fromString(data['type'] as String?),
      createdAt: rawCreatedAt is Timestamp
          ? rawCreatedAt.toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore({bool useServerTimestamp = false}) {
    return {
      'name': name,
      'ownerId': ownerId,
      'type': type.value,
      'created_at': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt),
    };
  }
}
