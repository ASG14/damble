import '../../../core/domain/user/user.dart';
import 'class_draft.dart';
import 'class_session.dart';

final class GymClass {
  const GymClass(
      {required this.id,
      required this.gymId,
      required this.title,
      required this.description,
      required this.coachIds,
      required this.sessions,
      required this.capacity,
      required this.enrolled,
      required this.priceToman});
  final String id;
  final String gymId;
  final String title;
  final String description;
  final List<UserId> coachIds;
  final List<ClassSession> sessions;
  final int capacity;
  final int enrolled;
  final int priceToman;
  DateTime? get endsAt => sessions.isEmpty
      ? null
      : sessions.map((s) => s.endsAt).reduce((a, b) => a.isAfter(b) ? a : b);
  bool get isCompleted => isCompletedAt(DateTime.now());
  bool isCompletedAt(DateTime now) => endsAt != null && !now.isBefore(endsAt!);
}

abstract interface class ClassesRepository {
  Future<List<GymClass>> listClasses(String gymId);
  Future<GymClass?> getClass({required String gymId, required String classId});
  Future<GymClass> createClass(
      {required String gymId, required GymClassDraft draft});
}

final class ClassesException implements Exception {
  const ClassesException(this.message);
  final String message;
  @override
  String toString() => message;
}
