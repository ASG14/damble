import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../data/mock_enrollments_repository.dart';
import '../../domain/enrollment.dart';

final enrollmentsRepositoryProvider = Provider<EnrollmentsRepository>((ref) {
  return MockEnrollmentsRepository(
    classesRepository: ref.watch(classesRepositoryProvider),
    usersRepository: ref.watch(usersRepositoryProvider),
  );
});

final classEnrollmentsProvider =
    FutureProvider.autoDispose.family<List<Enrollment>, String>((ref, classId) {
  return ref.watch(enrollmentsRepositoryProvider).listByClass(
        gymId: ref.watch(currentGymIdProvider),
        classId: classId,
      );
});

final classEnrollmentCountProvider =
    FutureProvider.autoDispose.family<int, String>((ref, classId) {
  return ref.watch(enrollmentsRepositoryProvider).activeCount(
        gymId: ref.watch(currentGymIdProvider),
        classId: classId,
      );
});
