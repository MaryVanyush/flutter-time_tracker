enum ShiftStatus {
  active,
  finished,
}

class Shift {
  final String id;
  final String userId;
  final DateTime startTime;
  final DateTime? endTime;
  final ShiftStatus status;
  final String? report;

  const Shift({
    required this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.status,
    this.report,
  });

  Duration get duration {
    if (endTime == null) {
      return DateTime.now().difference(startTime);
    }
    return endTime!.difference(startTime);
  }

  bool get isActive => status == ShiftStatus.active;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Shift &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          status == other.status &&
          report == other.report;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      startTime.hashCode ^
      endTime.hashCode ^
      status.hashCode ^
      report.hashCode;

  @override
  String toString() {
    return 'Shift{id: $id, userId: $userId, startTime: $startTime, endTime: $endTime, status: $status, report: $report}';
  }
}
