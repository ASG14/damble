
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/session/session.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../enrollments/domain/enrollment.dart';
import '../../../enrollments/presentation/providers/enrollments_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/attendance_record.dart';
import '../../domain/attendance_repository.dart';
import '../providers/attendance_providers.dart';

class ClassAttendanceScreen extends ConsumerWidget {
  const ClassAttendanceScreen({super.key, required this.classId});
  final String classId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final enrollments = ref.watch(classEnrollmentsProvider(classId));
    final attendance = ref.watch(attendanceForClassProvider(classId));
    final athletes = ref.watch(athletesProvider);
    GymClass? gymClass;
    for (final item in classes.valueOrNull ?? const <GymClass>[]) {
      if (item.id == classId) gymClass = item;
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(gymClass?.title ?? 'ثبت حضور و غیاب'),
      ),
      child: SafeArea(
        child: enrollments.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (_, __) => const Center(child: Text('خطا در دریافت اعضای کلاس.')),
          data: (items) {
            final activeEnrollments = items
                .where((item) => item.status == EnrollmentStatus.active)
                .toList(growable: false);
            final people = {
              for (final PersonRecord person
                  in athletes.valueOrNull ?? const <PersonRecord>[])
                person.user.id: person,
            };
            final records = attendance.valueOrNull ?? const <AttendanceRecord>[];
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(gymClass?.title ?? 'کلاس', style: AppText.title),
                        const SizedBox(height: 6),
                        Text(
                          'تاریخ جلسه: ${formatJalali(DateTime.now())}',
                          style: AppText.body,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'وضعیت هر ورزشکار را به‌صورت دستی ثبت کنید. ثبت مجدد، وضعیت قبلی را اصلاح می‌کند.',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                ),
                if (activeEnrollments.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text('ورزشکار ثبت‌نام‌شده و فعالی در این کلاس وجود ندارد.'),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final enrollment = activeEnrollments[index];
                        final athlete = people[enrollment.athleteId];
                        AttendanceRecord? record;
                        for (final item in records) {
                          if (item.enrollmentId == enrollment.id) {
                            record = item;
                            break;
                          }
                        }
                        return _AthleteAttendanceTile(
                          name: athlete?.user.fullName ?? 'ورزشکار حذف‌شده',
                          subtitle: athlete?.user.phone ?? enrollment.athleteId.value,
                          status: record?.status,
                          onSelect: (status) => _mark(
                            context,
                            ref,
                            enrollment,
                            status,
                          ),
                        );
                      },
                      childCount: activeEnrollments.length,
                    ),
                  ),
                if (attendance.isLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CupertinoActivityIndicator()),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _mark(
    BuildContext context,
    WidgetRef ref,
    Enrollment enrollment,
    AttendanceStatus status,
  ) async {
    try {
      await ref.read(attendanceRepositoryProvider).mark(
            gymId: ref.read(currentGymIdProvider),
            classId: classId,
            enrollmentId: enrollment.id,
            athleteId: enrollment.athleteId,
            date: DateTime.now(),
            status: status,
          );
      ref.invalidate(attendanceForClassProvider(classId));
    } on AttendanceException catch (error) {
      if (!context.mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          content: Text(error.message),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('باشه'),
            ),
          ],
        ),
      );
    }
  }
}

class _AthleteAttendanceTile extends StatelessWidget {
  const _AthleteAttendanceTile({
    required this.name,
    required this.subtitle,
    required this.status,
    required this.onSelect,
  });

  final String name;
  final String subtitle;
  final AttendanceStatus? status;
  final ValueChanged<AttendanceStatus> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.neutral1,
        border: Border.all(color: AppColors.separator),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppText.heading),
          const SizedBox(height: 2),
          Text(subtitle, style: AppText.caption),
          const SizedBox(height: AppSpacing.s2),
          Row(
            children: [
              Expanded(
                child: _StatusButton(
                  label: 'حاضر',
                  selected: status == AttendanceStatus.present,
                  color: AppColors.success,
                  onPressed: () => onSelect(AttendanceStatus.present),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: _StatusButton(
                  label: 'غایب',
                  selected: status == AttendanceStatus.absent,
                  color: AppColors.error,
                  onPressed: () => onSelect(AttendanceStatus.absent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(vertical: 9),
      color: selected ? color : AppColors.neutral2,
      borderRadius: BorderRadius.circular(9),
      onPressed: onPressed,
      child: Text(
        selected ? '✓ $label' : label,
        style: AppText.body.copyWith(
          color: selected ? AppColors.neutral1 : AppColors.neutral4,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
