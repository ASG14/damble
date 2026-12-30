import '../../../core/domain/user/user.dart';
import 'class_draft.dart';

/// دوره یا کلاس. هر کلاس به یک مربی و یک باشگاه تعلق دارد.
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
  /// ساعت محلی با قالب ۲۴ ساعته HH:mm.
  final String startTime;
  final int durationMinutes;
  final int capacity;
  final int enrolled;
  final int priceToman;
}

abstract interface class ClassesRepository {
  Future<List<GymClass>> listClasses(String gymId);

  Future<GymClass> createClass({
    required String gymId,
    required GymClassDraft draft,
  });
}

final class ClassesException implements Exception {
  const ClassesException(this.message);

  final String message;

  @override
  String toString() => message;
}
