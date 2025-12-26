import '../../../../core/network/dio_client.dart';
import '../../../../shared/models/user_model.dart';

class UsersRepository {
  final DioClient _dioClient;

  UsersRepository(this._dioClient);

  Future<UserModel> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await _dioClient.post('/users', data: userData);
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<List<UserModel>> getUsers({
    String? city,
    String? state,
    String? plan,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (city != null) queryParams['city'] = city;
      if (state != null) queryParams['state'] = state;
      if (plan != null) queryParams['plan'] = plan;

      final response = await _dioClient.get(
        '/users',
        queryParameters: queryParams,
      );

      return (response.data as List)
          .map((user) => UserModel.fromJson(user))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }

  Future<UserModel> getUserById(String id) async {
    try {
      final response = await _dioClient.get('/users/$id');
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  Future<UserModel> updateUser(String id, Map<String, dynamic> userData) async {
    try {
      final response = await _dioClient.patch('/users/$id', data: userData);
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<UserModel> deleteUser(String id) async {
    try {
      final response = await _dioClient.delete('/users/$id');
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }
}
