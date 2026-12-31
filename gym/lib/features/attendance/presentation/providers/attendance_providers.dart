import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../data/mock_attendance_repository.dart';
import '../../domain/attendance_record.dart';

final attendanceRepositoryProvider =
    Provider<AttendanceRepository>((ref) => MockAttendanceRepository());

/// کلید: "classId|sessionId"
final sessionAttendanceProvider =
    FutureProvider.family<List<AttendanceRecord>, String>((ref, key) {
  final p = key.split('|');
  return ref.watch(attendanceRepositoryProvider).listSession(
      gymId: ref.watch(currentGymIdProvider), classId: p[0], sessionId: p[1]);
});

/// true وقتی حضور و غیاب این جلسه ثبت شده باشد.
final sessionRecordedProvider =
    FutureProvider.family<bool, String>((ref, key) async {
  final records = await ref.watch(sessionAttendanceProvider(key).future);
  return records.isNotEmpty;
});
