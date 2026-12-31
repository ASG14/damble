import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../classes/domain/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/enrollment.dart';
import '../providers/enrollments_providers.dart';

class ClassEnrollmentsScreen extends ConsumerWidget {
  const ClassEnrollmentsScreen({super.key, required this.classId});

  final String classId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final enrollments = ref.watch(classEnrollmentsProvider(classId));
    final athletes = ref.watch(athletesProvider);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('ثبت‌نام ورزشکاران'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => _showAthletePicker(
              context, ref, athletes.valueOrNull ?? const []),
          child: const Icon(CupertinoIcons.person_add),
        ),
      ),
      child: SafeArea(
        child: classes.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (_, __) => Center(
            child: Text('خطا در دریافت اطلاعات کلاس.',
                style: AppText.caption(context)),
          ),
          data: (items) {
            GymClass? gymClass;
            for (final item in items) {
              if (item.id == classId) gymClass = item;
            }
            final selectedClass = gymClass;
            if (selectedClass == null) {
              return const Center(child: Text('کلاس یافت نشد.'));
            }
            return enrollments.when(
              loading: () => const Center(child: CupertinoActivityIndicator()),
              error: (_, __) => Center(
                child: CupertinoButton(
                  onPressed: () =>
                      ref.invalidate(classEnrollmentsProvider(classId)),
                  child: const Text('تلاش مجدد'),
                ),
              ),
              data: (records) {
                final activeCount = records
                    .where((e) => e.status == EnrollmentStatus.active)
                    .length;
                final people = {
                  for (final item
                      in athletes.valueOrNull ?? const <PersonRecord>[])
                    item.user.id: item
                };
                return ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  children: [
                    CupertinoListSection.insetGrouped(
                      header: Text(selectedClass.title),
                      footer: Text(
                        'ظرفیت: ${toPersianDigits('$activeCount')} از '
                        '${toPersianDigits('${selectedClass.capacity}')} نفر',
                      ),
                      children: records.isEmpty
                          ? [
                              CupertinoListTile(
                                title: Text(
                                  'هنوز ورزشکاری ثبت‌نام نشده است.',
                                  style: AppText.caption(context),
                                ),
                              ),
                            ]
                          : [
                              for (final enrollment in records)
                                _enrollmentTile(
                                  context,
                                  ref,
                                  enrollment,
                                  people[enrollment.athleteId],
                                ),
                            ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _enrollmentTile(
    BuildContext context,
    WidgetRef ref,
    Enrollment enrollment,
    PersonRecord? athlete,
  ) {
    final c = AppColors.of(context);
    final isActive = enrollment.status == EnrollmentStatus.active;
    return CupertinoListTile(
      title: Text(athlete?.user.fullName ?? 'ورزشکار حذف‌شده'),
      subtitle: Text(enrollment.status.label, style: AppText.caption(context)),
      trailing: isActive
          ? CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _cancel(context, ref, enrollment),
              child: Icon(CupertinoIcons.xmark_circle, color: c.danger),
            )
          : Icon(CupertinoIcons.check_mark_circled, color: c.success),
    );
  }

  Future<void> _showAthletePicker(
    BuildContext context,
    WidgetRef ref,
    List<PersonRecord> athletes,
  ) async {
    final activeAthletes = athletes
        .where((athlete) => athlete.user.status == UserStatus.active)
        .toList(growable: false);
    if (activeAthletes.isEmpty) {
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('ورزشکاری در دسترس نیست'),
          content: const Text('ابتدا از بخش ورزشکاران، یک ورزشکار ثبت کنید.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('متوجه شدم'),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        ),
      );
      return;
    }
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        title: const Text('انتخاب ورزشکار'),
        message: const Text('ورزشکار موردنظر را برای ثبت‌نام انتخاب کنید.'),
        actions: [
          for (final athlete in activeAthletes)
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(popupContext).pop();
                _enroll(context, ref, athlete.user.id);
              },
              child: Text(athlete.user.fullName),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(popupContext).pop(),
          child: const Text('انصراف'),
        ),
      ),
    );
  }

  Future<void> _enroll(
      BuildContext context, WidgetRef ref, UserId athleteId) async {
    try {
      await ref.read(enrollmentsRepositoryProvider).enroll(
            gymId: ref.read(currentGymIdProvider),
            classId: classId,
            athleteId: athleteId,
          );
      ref.invalidate(classEnrollmentsProvider(classId));
      ref.invalidate(classEnrollmentCountProvider(classId));
      if (context.mounted) {
        await _message(context, 'ورزشکار با موفقیت ثبت‌نام شد.');
      }
    } on EnrollmentsException catch (error) {
      if (context.mounted) await _message(context, error.message);
    }
  }

  Future<void> _cancel(
      BuildContext context, WidgetRef ref, Enrollment enrollment) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('لغو ثبت‌نام'),
        content: const Text('ثبت‌نام این ورزشکار لغو شود؟'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('لغو ثبت‌نام'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(enrollmentsRepositoryProvider).cancel(
            gymId: ref.read(currentGymIdProvider),
            enrollmentId: enrollment.id,
          );
      ref.invalidate(classEnrollmentsProvider(classId));
      ref.invalidate(classEnrollmentCountProvider(classId));
    } on EnrollmentsException catch (error) {
      if (context.mounted) await _message(context, error.message);
    }
  }

  Future<void> _message(BuildContext context, String message) =>
      showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          content: Text(message),
          actions: [
            CupertinoDialogAction(
              child: const Text('باشه'),
              onPressed: () => Navigator.of(ctx).pop(),
            )
          ],
        ),
      );
}
