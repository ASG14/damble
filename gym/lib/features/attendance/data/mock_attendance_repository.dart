import '../../../core/domain/user/user.dart';
import '../domain/attendance_record.dart';

class MockAttendanceRepository implements AttendanceRepository {
  final List<AttendanceRecord> _records = [];
  int _sequence = 1;
  @override
  Future<List<AttendanceRecord>> listSession(
          {required String gymId,
          required String classId,
          required String sessionId}) async =>
      List.unmodifiable(_records.where((r) =>
          r.gymId == gymId &&
          r.classId == classId &&
          r.sessionId == sessionId));
  @override
  Future<void> setStatus(
      {required String gymId,
      required String classId,
      required String sessionId,
      required UserId athleteId,
      required AttendanceStatus status,
      AttendanceSource source = AttendanceSource.manual}) async {
    final i = _records.indexWhere((r) =>
        r.gymId == gymId &&
        r.sessionId == sessionId &&
        r.athleteId == athleteId);
    final item = AttendanceRecord(
        id: i < 0 ? 'a${_sequence++}' : _records[i].id,
        gymId: gymId,
        classId: classId,
        sessionId: sessionId,
        athleteId: athleteId,
        status: status,
        recordedAt: DateTime.now(),
        source: source);
    if (i < 0) {
      _records.add(item);
    } else {
      _records[i] = item;
    }
  }
}
