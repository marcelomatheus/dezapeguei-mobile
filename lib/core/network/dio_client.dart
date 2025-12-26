import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../constants/storage_constants.dart';
import '../database/hive_service.dart';

class DioClient {
  late Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Dio get dio => _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _addInterceptors();
  }

  void _addInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final hasExplicitAuth =
              options.headers.containsKey('Authorization') &&
              options.headers['Authorization'] == null;

          if (!hasExplicitAuth) {
            final accessToken = HiveService.getAccessToken();
            if (accessToken != null && accessToken.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $accessToken';
            }
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          final isRefreshCall =
              error.requestOptions.path == ApiConstants.authRefresh;
          if (isRefreshCall) {
            return handler.next(error);
          }

          if (error.response?.statusCode == 401) {
            var refreshToken = await _secureStorage.read(
              key: StorageConstants.refreshTokenKey,
            );

            refreshToken ??= HiveService.getRefreshTokenCache();

            if (refreshToken != null && refreshToken.isNotEmpty) {
              try {
                final response = await _dio.post(
                  ApiConstants.authRefresh,
                  data: {'refreshToken': refreshToken},
                  options: Options(headers: {'Authorization': null}),
                );

                if (response.statusCode == 200) {
                  final newAccessToken = response.data['accessToken'];
                  final newRefreshToken = response.data['refreshToken'];

                  await HiveService.saveAccessToken(newAccessToken);
                  await _secureStorage.write(
                    key: StorageConstants.refreshTokenKey,
                    value: newRefreshToken,
                  );
                  await HiveService.saveRefreshTokenCache(newRefreshToken);

                  if (response.data['user'] != null) {
                    await HiveService.saveUser(response.data['user']);
                  }

                  error.requestOptions.headers['Authorization'] =
                      'Bearer $newAccessToken';
                  final clonedRequest = await _dio.fetch(error.requestOptions);
                  return handler.resolve(clonedRequest);
                }
              } catch (e) {
                await HiveService.clearAuth();
                await _secureStorage.delete(
                  key: StorageConstants.refreshTokenKey,
                );
                await HiveService.clearCache();
                return handler.reject(error);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => print(obj),
      ),
    );
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> uploadFiles(
    String path, {
    required List<MultipartFile> files,
    String fieldName = 'images',
    Map<String, dynamic>? data,
  }) async {
    final formData = FormData();

    for (var file in files) {
      formData.files.add(MapEntry(fieldName, file));
    }

    if (data != null) {
      data.forEach((key, value) {
        formData.fields.add(MapEntry(key, value.toString()));
      });
    }

    return await _dio.post(
      path,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }
}
