import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../data/mock_attendance_repository.dart';
import '../../domain/attendance_record.dart';

final attendanceRepositoryProvider =
    Provider<AttendanceRepository>((ref) => MockAttendanceRepository());
final sessionAttendanceProvider =
    FutureProvider.family<List<AttendanceRecord>, String>((ref, key) {
  final p = key.split('|');
  return ref.watch(attendanceRepositoryProvider).listSession(
      gymId: ref.watch(currentGymIdProvider), classId: p[0], sessionId: p[1]);
});
