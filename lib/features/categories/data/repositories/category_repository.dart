import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/category_model.dart';

class CategoryRepository {
  final DioClient _dioClient;

  CategoryRepository(this._dioClient);

  Future<CategoryModel> createCategory({
    required String name,
    List<String>? keywords,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.categories,
        data: {'name': name, if (keywords != null) 'keywords': keywords},
      );
      return CategoryModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CategoryModel>> getCategories({String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dioClient.get(
        ApiConstants.categories,
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data.map((json) => CategoryModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<CategoryModel> getCategoryById(String id) async {
    try {
      final response = await _dioClient.get(ApiConstants.categoryById(id));
      return CategoryModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<CategoryModel> updateCategory({
    required String id,
    String? name,
    List<String>? keywords,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (keywords != null) data['keywords'] = keywords;

      final response = await _dioClient.patch(
        ApiConstants.categoryById(id),
        data: data,
      );
      return CategoryModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _dioClient.delete(ApiConstants.categoryById(id));
    } catch (e) {
      rethrow;
    }
  }
}
