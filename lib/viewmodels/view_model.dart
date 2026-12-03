import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wishlist/services/auth.dart';
import 'package:wishlist/services/formatter.dart';
import 'package:wishlist/services/store.dart';

enum LoadState { idle, loading, successful, failed }

class ViewModel extends ChangeNotifier {
  LoadState loadState = .idle;
  String? errorMessage;
  List? collections;
  final _authService = AuthServices();
  final _storeService = StoreServices();
  final numberFormatter = [
    FilteringTextInputFormatter.digitsOnly,
    ThousandsSeparatorInputFormatter(),
  ];
  User? user;
  int _priceSum = 0;
  int get price => _priceSum;

  void checkLogged() async {
    user = await _authService.userSgnedIn();
    notifyListeners();
  }

  Future<void> googleSignin() async {
    loadState = .loading;
    notifyListeners();
    try {
      user = await _authService.signInWithGoogle();
      loadState = user != null ? .successful : .failed;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    if (email.isEmpty) {
      errorMessage = "Email is required";
      return;
    }
    loadState = .loading;
    notifyListeners();
    try {
      await _authService.resetPassword(email);
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    loadState = .loading;
    notifyListeners();
    try {
      await _authService.signOut();
      user = null;
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> sendVerificationEmail() async {
    loadState = .loading;
    notifyListeners();
    try {
      await user?.sendEmailVerification();
      await user?.reload();
      user = FirebaseAuth.instance.currentUser;
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    if (email.isEmpty) {
      errorMessage = "Email is required";
      return;
    }
    if (password.isEmpty) {
      errorMessage = "Password is required";
      return;
    }
    loadState = .loading;
    notifyListeners();
    try {
      user = await _authService.signIn(email, password);
      loadState = user != null ? .successful : .failed;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> register(
    String email,
    String password,
    String confPassword,
  ) async {
    if (email.isEmpty) {
      errorMessage = "Email is required";
      return;
    }
    if (password.isEmpty) {
      errorMessage = "Password is required";
      return;
    }
    if (password != confPassword) {
      errorMessage = "Passwords don't match";
      return;
    }
    loadState = .loading;
    notifyListeners();
    try {
      user = await _authService.register(email, password);
      loadState = user != null ? .successful : .failed;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> addItem(
    String title,
    String? image,
    String price,
    String? link,
    String? description,
  ) async {
    if (title.isEmpty) {
      loadState = .failed;
      errorMessage = "Title is required";
      return;
    }
    if (price.isEmpty) {
      loadState = .failed;
      errorMessage = "Price is required";
      return;
    }
    loadState = .loading;
    notifyListeners();
    try {
      await _storeService.addItem(
        title: title,
        image: image,
        link: link,
        price: price,
        description: description,
      );
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> editItem({
    required String itemId,
    String? title,
    String? image,
    String? price,
    String? link,
    String? description,
  }) async {
    loadState = .loading;
    notifyListeners();
    try {
      await _storeService.updateItem(
        itemId: itemId,
        data: {
          "title": ?title,
          "image": ?image,
          "link": ?link,
          "price": ?price,
          "description": ?description,
        },
      );
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  void removeItem(String itemId) async {
    loadState = .loading;
    await _storeService.deleteItem(itemId);
    loadState = .successful;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>? streamItems() {
    loadState = .loading;
    try {
      final snapShot = _storeService.streamAllItems();
      loadState = .successful;
      snapShot.listen((snapshot) {
        // int sum = 0;
        _priceSum = snapshot.docs.fold(
          0,
          (s, e) => s + int.parse(e['price'].replaceAll(',', '') ?? 0),
        );
        notifyListeners();
      });

      return snapShot;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    return null;
  }
}
