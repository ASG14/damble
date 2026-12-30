import '../../../core/domain/user/user.dart';

enum AttendanceStatus {
  present('حاضر'),
  absent('غایب');

  const AttendanceStatus(this.label);
  final String label;
}

enum AttendanceSource { manual, fingerprint }

final class AttendanceRecord {
  const AttendanceRecord(
      {required this.id,
      required this.gymId,
      required this.classId,
      required this.sessionId,
      required this.athleteId,
      required this.status,
      required this.recordedAt,
      this.source = AttendanceSource.manual});
  final String id, gymId, classId, sessionId;
  final UserId athleteId;
  final AttendanceStatus status;
  final DateTime recordedAt;
  final AttendanceSource source;
}

abstract interface class AttendanceRepository {
  Future<List<AttendanceRecord>> listSession(
      {required String gymId,
      required String classId,
      required String sessionId});
  Future<void> setStatus(
      {required String gymId,
      required String classId,
      required String sessionId,
      required UserId athleteId,
      required AttendanceStatus status,
      AttendanceSource source = AttendanceSource.manual});
}
