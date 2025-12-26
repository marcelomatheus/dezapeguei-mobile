import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/storage_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../shared/models/user_model.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthState _state = AuthState.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthState get state => _state;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _state == AuthState.authenticated && _user != null;
  String? get userId => _user?.id;

  AuthProvider(this._authRepository) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final accessToken = HiveService.getAccessToken();
      final userMap = HiveService.getUser();
      var refreshToken = await _secureStorage.read(
        key: StorageConstants.refreshTokenKey,
      );

      refreshToken ??= HiveService.getRefreshTokenCache();
      if (refreshToken != null) {
        await _secureStorage.write(
          key: StorageConstants.refreshTokenKey,
          value: refreshToken,
        );
      }

      if (accessToken != null && userMap != null && refreshToken != null) {
        _user = UserModel.fromJson(userMap);
        _state = AuthState.authenticated;
        notifyListeners();
      } else {
        _state = AuthState.unauthenticated;
        notifyListeners();
      }
    } catch (e) {
      _state = AuthState.unauthenticated;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? cpf,
  }) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      final authResponse = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
        cpf: cpf,
      );

      _user = authResponse.user;
      _state = AuthState.unauthenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      final authResponse = await _authRepository.login(
        email: email,
        password: password,
      );

      await HiveService.saveAccessToken(authResponse.accessToken);
      await _secureStorage.write(
        key: StorageConstants.refreshTokenKey,
        value: authResponse.refreshToken,
      );
      await HiveService.saveRefreshTokenCache(authResponse.refreshToken);
      await HiveService.saveUser(authResponse.user.toJson());

      _user = authResponse.user;
      _state = AuthState.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      await HiveService.clearAuth();
      await _secureStorage.delete(key: StorageConstants.refreshTokenKey);
      await HiveService.clearCache();

      _user = null;
      _state = AuthState.unauthenticated;
      notifyListeners();
    }
  }

  void updateUser(UserModel user) {
    _user = user;
    HiveService.saveUser(user.toJson());
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _state = _user != null
          ? AuthState.authenticated
          : AuthState.unauthenticated;
    }
    notifyListeners();
  }
}
