import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../attendance/domain/attendance_record.dart';
import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../classes/presentation/widgets/class_widgets.dart';
import '../../../users/domain/models/person_kind.dart';
import '../../../users/presentation/providers/users_feed_controller.dart';
import '../../../users/presentation/providers/users_providers.dart';

/// تعداد حضور و غیاب امروز بر اساس جلسات امروز همه‌ی کلاس‌ها.
final todayAttendanceProvider =
    FutureProvider<({int present, int absent})>((ref) async {
  final classes = await ref.watch(classesProvider.future);
  final now = ref.watch(classStatusClockProvider).valueOrNull ?? DateTime.now();
  var present = 0;
  var absent = 0;
  for (final e in todayEntries(classes, now)) {
    final key = '${e.gymClass.id}|${e.session.id}';
    final records = await ref.watch(sessionAttendanceProvider(key).future);
    for (final r in records) {
      if (r.status == AttendanceStatus.present) {
        present++;
      } else {
        absent++;
      }
    }
  }
  return (present: present, absent: absent);
});

/// تعداد کاربران بر اساس نقش. ورزشکاران و مربیان از فهرست کامل، نیروهای خدماتی از فید.
final userCountsProvider = Provider<({int athletes, int coaches, int staff})>((ref) {
  final athletes = ref.watch(athletesProvider).valueOrNull?.length ?? 0;
  final coaches = ref.watch(coachesProvider).valueOrNull?.length ?? 0;
  final staff = ref.watch(usersFeedProvider(PersonKind.staff)).items.length;
  return (athletes: athletes, coaches: coaches, staff: staff);
});
