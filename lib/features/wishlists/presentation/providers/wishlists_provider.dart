import 'package:flutter/foundation.dart';
import '../../data/repositories/wishlists_repository.dart';
import '../../domain/models/wishlist_model.dart';

enum WishlistsState { initial, loading, loaded, error }

class WishlistsProvider extends ChangeNotifier {
  final WishlistsRepository _repository;

  WishlistsState _state = WishlistsState.initial;
  List<WishlistModel> _wishlists = [];
  String? _error;

  WishlistsState get state => _state;
  List<WishlistModel> get wishlists => _wishlists;
  String? get errorMessage => _error;

  bool isWishlisted(String offerId) {
    return _wishlists.any((w) => w.offerId == offerId);
  }

  WishlistsProvider(this._repository);

  Future<void> fetchMyWishlists(String userId) async {
    try {
      _state = WishlistsState.loading;
      _error = null;
      notifyListeners();

      _wishlists = await _repository.getWishlists(userId: userId);
      _state = WishlistsState.loaded;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _state = WishlistsState.error;
      notifyListeners();
    }
  }

  Future<bool> createWishlist({
    required String name,
    required String userId,
  }) async {
    try {
      _state = WishlistsState.loading;
      notifyListeners();

      final created = await _repository.createWishlist(
        name: name,
        userId: userId,
      );

      _wishlists.insert(0, created);
      _state = WishlistsState.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _state = WishlistsState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteWishlist(String id) async {
    try {
      await _repository.deleteWishlist(id);
      _wishlists.removeWhere((w) => w.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _state = WishlistsState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addOfferToWishlist({
    required String userId,
    required String offerId,
  }) async {
    try {
      final entry = await _repository.addOfferToWishlist(
        userId: userId,
        offerId: offerId,
      );

      _wishlists = [
        ..._wishlists.where((w) => w.offerId != entry.offerId),
        entry,
      ];
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _state = WishlistsState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeOfferFromWishlist({
    required String userId,
    required String offerId,
  }) async {
    try {
      await _repository.removeOfferFromWishlist(
        userId: userId,
        offerId: offerId,
      );

      _wishlists.removeWhere((w) => w.offerId == offerId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _state = WishlistsState.error;
      notifyListeners();
      return false;
    }
  }
}
