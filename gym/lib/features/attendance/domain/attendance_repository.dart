
import '../../../core/domain/user/user.dart';
import 'attendance_record.dart';

abstract interface class AttendanceRepository {
  Future<List<AttendanceRecord>> listForClassDate({
    required String gymId,
    required String classId,
    required DateTime date,
  });

  Future<AttendanceRecord> mark({
    required String gymId,
    required String classId,
    required String enrollmentId,
    required UserId athleteId,
    required DateTime date,
    required AttendanceStatus status,
  });
}

final class AttendanceException implements Exception {
  const AttendanceException(this.message);
  final String message;

  @override
  String toString() => message;
}
