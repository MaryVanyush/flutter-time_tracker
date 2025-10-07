import '../entities/auth.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<AuthResult> login(AuthCredentials credentials);
  Future<AuthResult> register(AuthCredentials credentials);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<String?> getToken();
  Future<void> saveToken(String token);
  Future<void> clearToken();
}
