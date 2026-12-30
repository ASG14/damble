
import '../../../core/domain/user/user.dart';
import '../../enrollments/domain/enrollment.dart';
import '../domain/attendance_record.dart';
import '../domain/attendance_repository.dart';

class MockAttendanceRepository implements AttendanceRepository {
  MockAttendanceRepository({required EnrollmentsRepository enrollmentsRepository})
      : _enrollmentsRepository = enrollmentsRepository;

  final EnrollmentsRepository _enrollmentsRepository;
  final List<AttendanceRecord> _records = [];
  int _sequence = 1;

  DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

  @override
  Future<List<AttendanceRecord>> listForClassDate({
    required String gymId,
    required String classId,
    required DateTime date,
  }) async {
    return List.unmodifiable(_records.where((record) =>
        record.gymId == gymId &&
        record.classId == classId &&
        _day(record.sessionDate) == _day(date)));
  }

  @override
  Future<AttendanceRecord> mark({
    required String gymId,
    required String classId,
    required String enrollmentId,
    required UserId athleteId,
    required DateTime date,
    required AttendanceStatus status,
  }) async {
    final enrollments = await _enrollmentsRepository.listByClass(
      gymId: gymId,
      classId: classId,
    );
    final validEnrollment = enrollments.where((item) =>
        item.id == enrollmentId &&
        item.athleteId == athleteId &&
        item.status == EnrollmentStatus.active);
    if (validEnrollment.isEmpty) {
      throw const AttendanceException(
        'این ورزشکار ثبت‌نام فعال در کلاس ندارد.',
      );
    }

    final index = _records.indexWhere((record) =>
        record.gymId == gymId &&
        record.classId == classId &&
        record.enrollmentId == enrollmentId &&
        _day(record.sessionDate) == _day(date));
    final record = AttendanceRecord(
      id: index >= 0 ? _records[index].id : 'att-${_sequence++}',
      gymId: gymId,
      classId: classId,
      enrollmentId: enrollmentId,
      athleteId: athleteId,
      sessionDate: _day(date),
      status: status,
      markedAt: DateTime.now(),
    );
    if (index >= 0) {
      _records[index] = record;
    } else {
      _records.add(record);
    }
    return record;
  }
}
