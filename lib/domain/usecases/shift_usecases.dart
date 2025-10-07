import '../entities/shift.dart';
import '../repositories/shift_repository.dart';

class StartShiftUseCase {
  final ShiftRepository _shiftRepository;

  StartShiftUseCase(this._shiftRepository);

  Future<Shift> call(String userId) async {
    return await _shiftRepository.startShift(userId);
  }
}

class FinishShiftUseCase {
  final ShiftRepository _shiftRepository;

  FinishShiftUseCase(this._shiftRepository);

  Future<Shift> call(String shiftId, String? report) async {
    return await _shiftRepository.finishShift(shiftId, report);
  }
}

class GetUserShiftsUseCase {
  final ShiftRepository _shiftRepository;

  GetUserShiftsUseCase(this._shiftRepository);

  Future<List<Shift>> call(String userId) async {
    return await _shiftRepository.getUserShifts(userId);
  }
}

class GetActiveShiftUseCase {
  final ShiftRepository _shiftRepository;

  GetActiveShiftUseCase(this._shiftRepository);

  Future<Shift?> call(String userId) async {
    return await _shiftRepository.getActiveShift(userId);
  }
}
