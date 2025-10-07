import '../../domain/entities/shift.dart';

class ShiftModel extends Shift {
  const ShiftModel({
    required super.id,
    required super.userId,
    required super.startTime,
    super.endTime,
    required super.status,
    super.report,
  });

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    return ShiftModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null 
          ? DateTime.parse(json['endTime'] as String)
          : null,
      status: ShiftStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ShiftStatus.active,
      ),
      report: json['report'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'status': status.name,
      'report': report,
    };
  }

  factory ShiftModel.fromEntity(Shift shift) => ShiftModel(
        id: shift.id,
        userId: shift.userId,
        startTime: shift.startTime,
        endTime: shift.endTime,
        status: shift.status,
        report: shift.report,
      );

  Shift toEntity() => Shift(
        id: id,
        userId: userId,
        startTime: startTime,
        endTime: endTime,
        status: status,
        report: report,
      );
}
