import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/auth_response_model.dart';

class AuthRepository {
  final DioClient _dioClient;

  AuthRepository(this._dioClient);

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? cpf,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.authRegister,
        data: {
          'name': name,
          'email': email,
          'password': password,
          if (phone != null) 'phone': phone,
          if (cpf != null) 'cpf': cpf,
        },
      );

      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.authLogin,
        data: {'email': email, 'password': password},
      );

      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> refreshToken({required String refreshToken}) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.authRefresh,
        data: {'refreshToken': refreshToken},
      );

      return AuthResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _dioClient.post(ApiConstants.authLogout);
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> getProfile() async {
    try {
      final response = await _dioClient.get(ApiConstants.authProfile);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
