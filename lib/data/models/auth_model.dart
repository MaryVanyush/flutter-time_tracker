import '../../domain/entities/auth.dart';
import '../../domain/entities/user.dart';
import 'user_model.dart';

class AuthResultModel extends AuthResult {
  const AuthResultModel({
    required super.user,
    required super.token,
  });

  factory AuthResultModel.fromJson(Map<String, dynamic> json) {
    return AuthResultModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': (user as UserModel).toJson(),
      'token': token,
    };
  }

  factory AuthResultModel.fromEntity(AuthResult authResult) => AuthResultModel(
        user: authResult.user,
        token: authResult.token,
      );

  AuthResult toEntity() => AuthResult(
        user: user,
        token: token,
      );
}
