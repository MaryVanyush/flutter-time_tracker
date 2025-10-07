import '../entities/shift.dart';

abstract class ShiftRepository {
  Future<Shift> startShift(String userId);
  Future<Shift> finishShift(String shiftId, String? report);
  Future<List<Shift>> getUserShifts(String userId);
  Future<Shift?> getActiveShift(String userId);
}
