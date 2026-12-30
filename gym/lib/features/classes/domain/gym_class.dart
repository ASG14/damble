import '../../../core/domain/user/user.dart';

/// دوره یا کلاس. هر کلاس یک مربی، ظرفیت، قیمت و توضیحات دارد.
final class GymClass {
  const GymClass({
    required this.id,
    required this.title,
    required this.description,
    required this.coachId,
    required this.weekday,
    required this.startTime,
    required this.durationMinutes,
    required this.capacity,
    required this.enrolled,
    required this.priceToman,
  });

  final String id;
  final String title;
  final String description;
  final UserId coachId;
  final String weekday;
  final String startTime;
  final int durationMinutes;
  final int capacity;
  final int enrolled;
  final int priceToman;
}

abstract interface class ClassesRepository {
  Future<List<GymClass>> listClasses(String gymId);
}
