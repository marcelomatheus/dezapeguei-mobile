import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/offer_model.dart';

class OfferRepository {
  final DioClient _dioClient;

  OfferRepository(this._dioClient);

  Future<List<OfferModel>> getOffers({
    OfferStatus? status,
    String? categoryId,
    String? sellerId,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status.value;
      if (categoryId != null) queryParams['categoryId'] = categoryId;
      if (sellerId != null) queryParams['sellerId'] = sellerId;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final response = await _dioClient.get(
        ApiConstants.offers,
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data.map((json) => OfferModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<OfferModel> getOfferById(String id) async {
    try {
      final response = await _dioClient.get(ApiConstants.offerById(id));
      return OfferModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<OfferModel> createOffer({
    required String title,
    required String description,
    required double price,
    required String categoryId,
    required String sellerId,
    required OfferCondition condition,
    List<String>? imageUrl,
    double? promotion,
    List<String>? keywords,
    List<Map<String, String>>? specifications,
    OfferStatus? status,
  }) async {
    try {
      final data = {
        'title': title,
        'description': description,
        'price': price,
        'categoryId': categoryId,
        'sellerId': sellerId,
        'condition': condition.value,
        if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
        if (promotion != null) 'promotion': promotion,
        if (keywords != null && keywords.isNotEmpty) 'keywords': keywords,
        if (specifications != null && specifications.isNotEmpty)
          'specifications': specifications,
        if (status != null) 'status': status.value,
      };

      final response = await _dioClient.post(ApiConstants.offers, data: data);
      return OfferModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<OfferModel> updateOffer({
    required String id,
    String? title,
    String? description,
    double? price,
    String? categoryId,
    OfferCondition? condition,
    List<String>? imageUrl,
    double? promotion,
    List<String>? keywords,
    List<Map<String, String>>? specifications,
    OfferStatus? status,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (description != null) data['description'] = description;
      if (price != null) data['price'] = price;
      if (categoryId != null) data['categoryId'] = categoryId;
      if (condition != null) data['condition'] = condition.value;
      if (imageUrl != null) data['imageUrl'] = imageUrl;
      if (promotion != null) data['promotion'] = promotion;
      if (keywords != null) data['keywords'] = keywords;
      if (specifications != null) data['specifications'] = specifications;
      if (status != null) data['status'] = status.value;

      final response = await _dioClient.patch(
        ApiConstants.offerById(id),
        data: data,
      );
      return OfferModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteOffer(String id) async {
    try {
      await _dioClient.delete(ApiConstants.offerById(id));
    } catch (e) {
      rethrow;
    }
  }

  Future<List<String>> uploadImages(List<File> imageFiles) async {
    try {
      final multipartFiles = <MultipartFile>[];

      for (var file in imageFiles) {
        final multipartFile = await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        );
        multipartFiles.add(multipartFile);
      }

      final response = await _dioClient.uploadFiles(
        ApiConstants.offersUploadImages,
        files: multipartFiles,
        fieldName: 'images',
      );

      final data = response.data as Map<String, dynamic>;
      final imageUrls = (data['imageUrls'] as List<dynamic>)
          .map((e) => e.toString())
          .toList();

      return imageUrls;
    } catch (e) {
      rethrow;
    }
  }
}
