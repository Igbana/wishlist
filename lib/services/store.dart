import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wishlist/services/auth.dart';
//  keytool -list -v -alias androiddebugkey -keystore C:\Users\Igbana\.android\debug.keystore

class StoreServices {
  User? get user => AuthServices().currentUser;

  Future<void> addItem({
    required String title,
    String? image,
    required String price,
    String? link,
    String? description,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('items')
        .add({
          'title': title,
          'image': image ?? '',
          'price': price,
          'link': link ?? '',
          'description': description ?? '',
        });
  }

  Future<Map?> getItem(String itemId) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('items')
        .doc(itemId)
        .get();
    return doc.data();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamAllItems() {
    final snapshot = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('items')
        .snapshots();
    return snapshot;
  }

  Future<void> updateItem({
    required String itemId,
    required Map<String, String> data,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('items')
        .doc(itemId)
        .update(data);
  }

  Future<void> deleteItem(String itemId) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('items')
        .doc(itemId)
        .delete();
  }
}
