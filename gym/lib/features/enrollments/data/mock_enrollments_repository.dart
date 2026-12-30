import '../../../core/domain/user/user.dart';
import '../../classes/domain/gym_class.dart';
import '../../users/domain/models/person_kind.dart';
import '../../users/domain/repositories/users_repository.dart';
import '../domain/enrollment.dart';

/// مخزن موقت ثبت‌نام‌ها؛ در فاز بک‌اند با API جایگزین می‌شود.
class MockEnrollmentsRepository implements EnrollmentsRepository {
  MockEnrollmentsRepository({
    required ClassesRepository classesRepository,
    required UsersRepository usersRepository,
  })  : _classesRepository = classesRepository,
        _usersRepository = usersRepository {
    // داده‌های نمونه با تعداد ثبت‌نام نمایش‌داده‌شده در کلاس‌های نمونه هماهنگ‌اند.
    const athleteIds = <String>[
      'u3',
      'u4',
      'u7',
      'u8',
      'u11',
      'u12',
      'u15',
      'u16',
      'u19',
      'u20',
      'u23',
      'u24',
    ];
    var sequence = 1;
    for (final athleteId in athleteIds) {
      _enrollments.add(Enrollment(
        id: 'e${sequence++}',
        gymId: 'gym-1',
        classId: 'c1',
        athleteId: UserId(athleteId),
        enrolledAt: DateTime(2026, 1, 1).add(Duration(days: sequence)),
      ));
    }
    for (final athleteId in athleteIds.take(10)) {
      _enrollments.add(Enrollment(
        id: 'e${sequence++}',
        gymId: 'gym-1',
        classId: 'c2',
        athleteId: UserId(athleteId),
        enrolledAt: DateTime(2026, 1, 2).add(Duration(days: sequence)),
      ));
    }
    _sequence = sequence;
  }

  final ClassesRepository _classesRepository;
  final UsersRepository _usersRepository;
  final List<Enrollment> _enrollments = [];
  int _sequence = 1;

  Future<GymClass> _getClass(
      {required String gymId, required String classId}) async {
    final classes = await _classesRepository.listClasses(gymId);
    for (final gymClass in classes) {
      if (gymClass.id == classId) return gymClass;
    }
    throw const EnrollmentsException('کلاس مورد نظر در این باشگاه یافت نشد.');
  }

  @override
  Future<List<Enrollment>> listByClass({
    required String gymId,
    required String classId,
  }) async {
    await _getClass(gymId: gymId, classId: classId);
    final result = _enrollments
        .where((item) => item.gymId == gymId && item.classId == classId)
        .toList()
      ..sort((a, b) => b.enrolledAt.compareTo(a.enrolledAt));
    return List.unmodifiable(result);
  }

  @override
  Future<int> activeCount(
      {required String gymId, required String classId}) async {
    final items = await listByClass(gymId: gymId, classId: classId);
    return items.where((item) => item.status == EnrollmentStatus.active).length;
  }

  @override
  Future<Enrollment> enroll({
    required String gymId,
    required String classId,
    required UserId athleteId,
  }) async {
    final gymClass = await _getClass(gymId: gymId, classId: classId);
    final athlete = await _usersRepository.getById(gymId: gymId, id: athleteId);
    if (athlete.kind != PersonKind.athlete) {
      throw const EnrollmentsException(
          'فقط ورزشکاران را می‌توان در کلاس ثبت‌نام کرد.');
    }
    if (athlete.user.status != UserStatus.active) {
      throw const EnrollmentsException(
          'فقط ورزشکاران با حساب فعال امکان ثبت‌نام دارند.');
    }

    final existingIndex = _enrollments.indexWhere((item) =>
        item.gymId == gymId &&
        item.classId == classId &&
        item.athleteId == athleteId);
    if (existingIndex >= 0 &&
        _enrollments[existingIndex].status == EnrollmentStatus.active) {
      throw const EnrollmentsException(
          'این ورزشکار قبلاً در کلاس ثبت‌نام شده است.');
    }

    final count = _enrollments
        .where((item) =>
            item.gymId == gymId &&
            item.classId == classId &&
            item.status == EnrollmentStatus.active)
        .length;
    if (count >= gymClass.capacity) {
      throw const EnrollmentsException('ظرفیت این کلاس تکمیل شده است.');
    }

    if (existingIndex >= 0) {
      final reactivated =
          _enrollments[existingIndex].copyWith(status: EnrollmentStatus.active);
      _enrollments[existingIndex] = reactivated;
      return reactivated;
    }

    final enrollment = Enrollment(
      id: 'e${_sequence++}',
      gymId: gymId,
      classId: classId,
      athleteId: athleteId,
      enrolledAt: DateTime.now(),
    );
    _enrollments.add(enrollment);
    return enrollment;
  }

  @override
  Future<Enrollment> cancel({
    required String gymId,
    required String enrollmentId,
  }) async {
    final index = _enrollments.indexWhere(
      (item) => item.gymId == gymId && item.id == enrollmentId,
    );
    if (index < 0) {
      throw const EnrollmentsException('ثبت‌نام مورد نظر یافت نشد.');
    }
    final current = _enrollments[index];
    if (current.status == EnrollmentStatus.cancelled) return current;
    final cancelled = current.copyWith(status: EnrollmentStatus.cancelled);
    _enrollments[index] = cancelled;
    return cancelled;
  }
}
