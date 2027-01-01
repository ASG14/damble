import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/navigation/app_top_bar.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../../classes/presentation/providers/classes_providers.dart';
import '../../../users/domain/models/person_record.dart';
import '../../../users/presentation/providers/users_providers.dart';
import '../../domain/enrollment.dart';
import '../providers/enrollments_providers.dart';
import '../wizards/enroll_wizard.dart';

class ClassEnrollmentsScreen extends ConsumerWidget {
  const ClassEnrollmentsScreen({super.key, required this.classId});

  final String classId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesProvider);
    final enrollments = ref.watch(classEnrollmentsProvider(classId));
    final athletes = ref.watch(athletesProvider).valueOrNull ?? const <PersonRecord>[];

    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'ثبت‌نام ورزشکاران'),
      child: SafeArea(
        child: classes.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (_, __) => Center(
            child: Text('خطا در دریافت اطلاعات کلاس.', style: AppText.caption(context)),
          ),
          data: (items) {
            var title = '';
            var capacity = 0;
            var found = false;
            for (final item in items) {
              if (item.id == classId) {
                found = true;
                title = item.title;
                capacity = item.capacity;
              }
            }
            if (!found) return const Center(child: Text('کلاس یافت نشد.'));

            return enrollments.when(
              loading: () => const Center(child: CupertinoActivityIndicator()),
              error: (_, __) => Center(
                child: CupertinoButton(
                  onPressed: () => ref.invalidate(classEnrollmentsProvider(classId)),
                  child: const Text('تلاش مجدد'),
                ),
              ),
              data: (records) {
                final activeCount = records
                    .where((e) => e.status == EnrollmentStatus.active)
                    .length;
                final people = {for (final p in athletes) p.user.id: p};
                return ListView(
                  padding: EdgeInsets.only(top: navBarInset(context), bottom: AppSpacing.s8),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: AppPrimaryButton(
                        label: 'افزودن ورزشکار',
                        icon: CupertinoIcons.person_add,
                        onPressed: () => showWizardSheet<bool>(
                          context,
                          builder: (_) => EnrollWizard(classId: classId),
                        ),
                      ),
                    ),
                    CupertinoListSection.insetGrouped(
                      header: Text(title),
                      footer: Text(
                        'ظرفیت: ${toPersianDigits('$activeCount')} از '
                        '${toPersianDigits('$capacity')} نفر',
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
                              for (final e in records)
                                _enrollmentTile(
                                    context, ref, e, people[e.athleteId]),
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
      if (context.mounted) await showAppMessage(context, error.message);
    }
  }
}
