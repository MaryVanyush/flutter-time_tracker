import '../models/shift_model.dart';
import '../services/shift_api_service.dart';
import '../../domain/entities/shift.dart';
import '../../domain/repositories/shift_repository.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  final ShiftApiService _shiftApiService;

  ShiftRepositoryImpl(this._shiftApiService);

  @override
  Future<Shift> startShift(String userId) async {
    final shiftModel = await _shiftApiService.startShift(userId);
    return shiftModel.toEntity();
  }

  @override
  Future<Shift> finishShift(String shiftId, String? report) async {
    final shiftModel = await _shiftApiService.finishShift(shiftId, report);
    return shiftModel.toEntity();
  }

  @override
  Future<List<Shift>> getUserShifts(String userId) async {
    final shiftModels = await _shiftApiService.getUserShifts(userId);
    return shiftModels.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Shift?> getActiveShift(String userId) async {
    final shiftModel = await _shiftApiService.getActiveShift(userId);
    return shiftModel?.toEntity();
  }
}
