import 'package:dio/dio.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';
import '../../domain/entities/auth.dart';

class AuthApiService {
  final Dio _dio;

  AuthApiService(this._dio);

  Future<AuthResultModel> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      return AuthResultModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResultModel> register(String email, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'password': password,
      });

      return AuthResultModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Ошибка соединения. Проверьте интернет-соединение.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return Exception('Неверный email или пароль');
        } else if (statusCode == 400) {
          return Exception('Некорректные данные');
        } else if (statusCode == 409) {
          return Exception('Пользователь с таким email уже существует');
        }
        return Exception('Ошибка сервера: $statusCode');
      default:
        return Exception('Произошла ошибка: ${e.message}');
    }
  }
}
