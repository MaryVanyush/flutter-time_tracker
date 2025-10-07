import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';
import '../services/auth_api_service.dart';
import '../../domain/entities/auth.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApiService _authApiService;
  final SharedPreferences _sharedPreferences;

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'current_user';

  AuthRepositoryImpl(this._authApiService, this._sharedPreferences);

  @override
  Future<AuthResult> login(AuthCredentials credentials) async {
    final authResult = await _authApiService.login(
      credentials.email,
      credentials.password,
    );

    await saveToken(authResult.token);
    await _saveUser(authResult.user);

    return authResult.toEntity();
  }

  @override
  Future<AuthResult> register(AuthCredentials credentials) async {
    final authResult = await _authApiService.register(
      credentials.email,
      credentials.password,
    );

    await saveToken(authResult.token);
    await _saveUser(authResult.user);

    return authResult.toEntity();
  }

  @override
  Future<void> logout() async {
    await clearToken();
    await _clearUser();
  }

  @override
  Future<User?> getCurrentUser() async {
    final userId = _sharedPreferences.getString('${_userKey}_id');
    final userEmail = _sharedPreferences.getString('${_userKey}_email');
    final userName = _sharedPreferences.getString('${_userKey}_name');
    
    if (userId == null || userEmail == null || userName == null) {
      return null;
    }

    return User(
      id: userId,
      email: userEmail,
      name: userName,
    );
  }

  @override
  Future<String?> getToken() async {
    return _sharedPreferences.getString(_tokenKey);
  }

  @override
  Future<void> saveToken(String token) async {
    await _sharedPreferences.setString(_tokenKey, token);
  }

  @override
  Future<void> clearToken() async {
    await _sharedPreferences.remove(_tokenKey);
  }

  Future<void> _saveUser(User user) async {
    await _sharedPreferences.setString('${_userKey}_id', user.id);
    await _sharedPreferences.setString('${_userKey}_email', user.email);
    await _sharedPreferences.setString('${_userKey}_name', user.name);
  }

  Future<void> _clearUser() async {
    await _sharedPreferences.remove('${_userKey}_id');
    await _sharedPreferences.remove('${_userKey}_email');
    await _sharedPreferences.remove('${_userKey}_name');
  }
}
