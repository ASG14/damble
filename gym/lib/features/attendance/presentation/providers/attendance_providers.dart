
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../data/mock_attendance_repository.dart';
import '../../domain/attendance_record.dart';
import '../../domain/attendance_repository.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return MockAttendanceRepository(
    enrollmentsRepository: ref.watch(enrollmentsRepositoryProvider),
  );
});

final attendanceForClassProvider =
    FutureProvider.autoDispose.family<List<AttendanceRecord>, String>(
  (ref, classId) => ref.watch(attendanceRepositoryProvider).listForClassDate(
        gymId: ref.watch(currentGymIdProvider),
        classId: classId,
        date: DateTime.now(),
      ),
);
