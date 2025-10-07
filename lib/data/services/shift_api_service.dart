import 'package:dio/dio.dart';
import '../models/shift_model.dart';
import '../../domain/entities/shift.dart';

class ShiftApiService {
  final Dio _dio;

  ShiftApiService(this._dio);

  Future<ShiftModel> startShift(String userId) async {
    try {
      final response = await _dio.post('/shifts/start', data: {
        'userId': userId,
      });

      return ShiftModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ShiftModel> finishShift(String shiftId, String? report) async {
    try {
      final response = await _dio.patch('/shifts/finish', data: {
        'shiftId': shiftId,
        'report': report,
      });

      return ShiftModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ShiftModel>> getUserShifts(String userId) async {
    try {
      final response = await _dio.get('/shifts', queryParameters: {
        'userId': userId,
      });

      final List<dynamic> data = response.data;
      return data.map((json) => ShiftModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ShiftModel?> getActiveShift(String userId) async {
    try {
      final response = await _dio.get('/shifts/active', queryParameters: {
        'userId': userId,
      });

      if (response.data == null) {
        return null;
      }

      return ShiftModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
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
          return Exception('Необходима авторизация');
        } else if (statusCode == 400) {
          return Exception('Некорректные данные');
        } else if (statusCode == 404) {
          return Exception('Смена не найдена');
        }
        return Exception('Ошибка сервера: $statusCode');
      default:
        return Exception('Произошла ошибка: ${e.message}');
    }
  }
}
