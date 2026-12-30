import '../../../core/domain/user/user.dart';

/// ثبت‌نام یک ورزشکار در یکی از کلاس‌های باشگاه.
enum EnrollmentStatus {
  active('فعال'),
  cancelled('لغوشده');

  const EnrollmentStatus(this.label);
  final String label;
}

final class Enrollment {
  const Enrollment({
    required this.id,
    required this.gymId,
    required this.classId,
    required this.athleteId,
    required this.enrolledAt,
    this.status = EnrollmentStatus.active,
  });

  final String id;
  final String gymId;
  final String classId;
  final UserId athleteId;
  final DateTime enrolledAt;
  final EnrollmentStatus status;

  Enrollment copyWith({EnrollmentStatus? status}) => Enrollment(
        id: id,
        gymId: gymId,
        classId: classId,
        athleteId: athleteId,
        enrolledAt: enrolledAt,
        status: status ?? this.status,
      );
}

abstract interface class EnrollmentsRepository {
  Future<List<Enrollment>> listByClass({
    required String gymId,
    required String classId,
  });

  Future<int> activeCount({
    required String gymId,
    required String classId,
  });

  Future<Enrollment> enroll({
    required String gymId,
    required String classId,
    required UserId athleteId,
  });

  Future<Enrollment> cancel({
    required String gymId,
    required String enrollmentId,
  });
}

final class EnrollmentsException implements Exception {
  const EnrollmentsException(this.message);
  final String message;

  @override
  String toString() => message;
}
