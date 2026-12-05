import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wishlist/models/wishlist.dart';
import 'package:wishlist/services/auth.dart';
import 'package:wishlist/services/formatter.dart';
import 'package:wishlist/services/store.dart';

enum LoadState { idle, loading, successful, failed }

class ViewModel extends ChangeNotifier {
  LoadState loadState = .idle;
  String? errorMessage;
  List<Wishlist> wishlists = [];
  Wishlist? activeWishlist;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> items = [];
  bool loadingWishlists = false;
  bool loadingItems = false;
  String? itemsError;

  final _authService = AuthServices();
  final _storeService = StoreServices();
  final numberFormatter = [
    FilteringTextInputFormatter.digitsOnly,
    ThousandsSeparatorInputFormatter(),
  ];

  User? user;
  int _priceSum = 0;
  int get price => _priceSum;
  String? get activeWishlistId => activeWishlist?.id;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSub;

  @override
  void dispose() {
    _itemsSub?.cancel();
    super.dispose();
  }

  void checkLogged() async {
    user = await _authService.userSgnedIn();
    notifyListeners();
    if (user != null) {
      await loadWishlists();
    }
  }

  Future<void> loadWishlists({String? selectId}) async {
    if (user == null) return;
    loadingWishlists = true;
    notifyListeners();
    try {
      wishlists = await _storeService.ensureDefaultWishlist();
      if (wishlists.isEmpty) {
        activeWishlist = null;
        await _clearItemsSubscription();
      } else {
        final targetId = selectId ?? activeWishlist?.id;
        final match = targetId == null
            ? null
            : wishlists.where((w) => w.id == targetId).firstOrNull;
        final nextWishlist = match ?? wishlists.first;
        final changed = nextWishlist.id != activeWishlist?.id || _itemsSub == null;
        activeWishlist = nextWishlist;
        if (changed) {
          _subscribeToItems(nextWishlist.id);
        }
      }
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
    } finally {
      loadingWishlists = false;
      notifyListeners();
    }
  }

  void selectWishlist(Wishlist wishlist) {
    if (activeWishlist?.id == wishlist.id) return;
    activeWishlist = wishlist;
    _subscribeToItems(wishlist.id);
    notifyListeners();
  }

  Future<void> createWishlist(
    String name, {
    WishlistType type = WishlistType.personal,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      loadState = .failed;
      errorMessage = 'Wishlist name is required';
      notifyListeners();
      return;
    }
    loadState = .loading;
    notifyListeners();
    try {
      final newId = await _storeService.createWishlist(
        name: trimmed,
        type: type,
      );
      await loadWishlists(selectId: newId);
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> renameWishlist(String wishlistId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      loadState = .failed;
      errorMessage = 'Wishlist name is required';
      notifyListeners();
      return;
    }
    loadState = .loading;
    notifyListeners();
    try {
      await _storeService.renameWishlist(
        wishlistId: wishlistId,
        name: trimmed,
      );
      await loadWishlists(selectId: activeWishlist?.id);
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  Future<void> deleteWishlist(String wishlistId) async {
    loadState = .loading;
    notifyListeners();
    try {
      await _storeService.deleteWishlist(wishlistId);
      final nextSelection = activeWishlist?.id == wishlistId
          ? null
          : activeWishlist?.id;
      if (activeWishlist?.id == wishlistId) {
        activeWishlist = null;
      }
      await loadWishlists(selectId: nextSelection);
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }

  void _subscribeToItems(String wishlistId) {
    _itemsSub?.cancel();
    items = [];
    _priceSum = 0;
    itemsError = null;
    loadingItems = true;

    _itemsSub = _storeService
        .streamWishlistItems(wishlistId)
        .listen(
          (snapshot) {
            items = snapshot.docs;
            _priceSum = snapshot.docs.fold<int>(0, (sum, doc) {
              final raw = doc.data()['price']?.toString() ?? '';
              final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
              return sum + (int.tryParse(digits) ?? 0);
            });
            loadingItems = false;
            itemsError = null;
            notifyListeners();
          },
          onError: (Object err) {
            itemsError = err.toString();
            loadingItems = false;
            debugPrint(err.toString());
            notifyListeners();
          },
        );
  }

  Future<void> _clearItemsSubscription() async {
    await _itemsSub?.cancel();
    _itemsSub = null;
    items = [];
    _priceSum = 0;
    itemsError = null;
    loadingItems = false;
  }

  Future<void> googleSignin() async {
    loadState = .loading;
    notifyListeners();
    try {
      user = await _authService.signInWithGoogle();
      if (user != null) {
        await loadWishlists();
        loadState = .successful;
      } else {
        loadState = .failed;
      }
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
      await _clearItemsSubscription();
      user = null;
      wishlists = [];
      activeWishlist = null;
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
      if (user != null) {
        await loadWishlists();
        loadState = .successful;
      } else {
        loadState = .failed;
      }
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
      if (user != null) {
        await loadWishlists();
        loadState = .successful;
      } else {
        loadState = .failed;
      }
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
    String? description, {
    String? wishlistId,
  }) async {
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
      if (wishlistId == null && activeWishlistId == null) {
        await loadWishlists();
      }
      final targetWishlistId = wishlistId ?? activeWishlistId;
      if (targetWishlistId == null) {
        throw StateError('No active wishlist selected');
      }
      await _storeService.addItem(
        wishlistId: targetWishlistId,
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
    String? wishlistId,
    String? title,
    String? image,
    String? price,
    String? link,
    String? description,
  }) async {
    loadState = .loading;
    notifyListeners();
    try {
      final targetWishlistId = wishlistId ?? activeWishlistId;
      if (targetWishlistId == null) {
        throw StateError('No active wishlist selected');
      }
      await _storeService.updateItem(
        wishlistId: targetWishlistId,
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

  Future<void> removeItem(String itemId, {String? wishlistId}) async {
    loadState = .loading;
    notifyListeners();
    try {
      final targetWishlistId = wishlistId ?? activeWishlistId;
      if (targetWishlistId == null) {
        throw StateError('No active wishlist selected');
      }
      await _storeService.deleteItem(
        wishlistId: targetWishlistId,
        itemId: itemId,
      );
      loadState = .successful;
    } catch (e) {
      errorMessage = e.toString();
      debugPrint(e.toString());
      loadState = .failed;
    }
    notifyListeners();
  }
}
