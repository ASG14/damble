import '../../../core/domain/user/user.dart';
import 'class_draft.dart';

/// دوره یا کلاس متعلق به یک باشگاه و یک مربی.
final class GymClass {
  const GymClass({
    required this.id,
    required this.gymId,
    required this.title,
    required this.description,
    required this.coachId,
    required this.weekday,
    required this.startTime,
    required this.durationMinutes,
    required this.capacity,
    required this.enrolled,
    required this.priceToman,
    this.isActive = true,
  });

  final String id;
  final String gymId;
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
  final bool isActive;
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
