import '../../../core/domain/user/user.dart';
import 'class_session.dart';

final class GymClassDraft {
  const GymClassDraft(
      {required this.title,
      required this.description,
      required this.coachIds,
      required this.sessions,
      required this.capacity,
      required this.priceToman});
  final String title;
  final String description;
  final List<UserId> coachIds;
  final List<ClassSessionDraft> sessions;
  final int capacity;
  final int priceToman;
}
