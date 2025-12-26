import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/wishlist_model.dart';

class WishlistsRepository {
  final DioClient _dioClient;

  WishlistsRepository(this._dioClient);

  Future<WishlistModel> createWishlist({
    required String name,
    required String userId,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.wishlists,
      data: {'name': name, 'userId': userId},
    );
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<WishlistModel>> getWishlists({String? userId}) async {
    final response = await _dioClient.get(
      ApiConstants.wishlists,
      queryParameters: {if (userId != null) 'userId': userId},
    );
    return (response.data as List)
        .map((json) => WishlistModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<WishlistModel> getWishlistById(String id) async {
    final response = await _dioClient.get(ApiConstants.wishlistById(id));
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<WishlistModel> updateWishlist({
    required String id,
    String? name,
    String? userId,
  }) async {
    final response = await _dioClient.patch(
      ApiConstants.wishlistById(id),
      data: {
        if (name != null) 'name': name,
        if (userId != null) 'userId': userId,
      },
    );
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteWishlist(String id) async {
    await _dioClient.delete(ApiConstants.wishlistById(id));
  }

  Future<WishlistModel> addOfferToWishlist({
    required String userId,
    required String offerId,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.wishlistItems,
      data: {'offerId': offerId, 'userId': userId},
    );
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> removeOfferFromWishlist({
    required String userId,
    required String offerId,
  }) async {
    await _dioClient.delete(
      ApiConstants.wishlistItems,
      data: {'offerId': offerId, 'userId': userId},
    );
  }
}
