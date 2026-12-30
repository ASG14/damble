
import '../../../core/domain/user/user.dart';

enum AttendanceStatus {
  present('حاضر'),
  absent('غایب');

  const AttendanceStatus(this.label);
  final String label;
}

final class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.gymId,
    required this.classId,
    required this.enrollmentId,
    required this.athleteId,
    required this.sessionDate,
    required this.status,
    required this.markedAt,
    this.source = AttendanceSource.manual,
  });

  final String id;
  final String gymId;
  final String classId;
  final String enrollmentId;
  final UserId athleteId;
  final DateTime sessionDate;
  final AttendanceStatus status;
  final DateTime markedAt;
  final AttendanceSource source;
}

enum AttendanceSource {
  manual,
  fingerprint,
}
