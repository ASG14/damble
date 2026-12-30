import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../domain/models/athlete_profile.dart';
import '../../domain/models/coach_profile.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/staff_profile.dart';
import '../../domain/repositories/users_repository.dart';
import '../providers/users_feed_controller.dart';
import '../providers/users_providers.dart';
import '../widgets/info_row.dart';
import '../widgets/status_badge.dart';
import '../widgets/user_avatar.dart';

/// شناسنامه‌ی کاربر و عملیات مدیریتی مرتبط با آن.
class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key, required this.id});

  final UserId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(userDetailProvider(id));

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('شناسنامه'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => context.push('/users/edit/${id.value}'),
          child: const Text('ویرایش'),
        ),
      ),
      child: detail.when(
        loading: () => const Center(child: CupertinoActivityIndicator()),
        error: (e, _) => Center(
          child: Text(
            e is UsersException ? e.message : 'خطا در بارگذاری اطلاعات',
          ),
        ),
        data: (record) => _ProfileBody(record: record),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.record});

  final PersonRecord record;

  Future<void> _changeStatus(BuildContext context, WidgetRef ref) async {
    final selected = await showCupertinoModalPopup<UserStatus>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('تغییر وضعیت حساب'),
        message: const Text('وضعیت جدید کاربر را انتخاب کنید.'),
        actions: [
          for (final status in UserStatus.values)
            CupertinoActionSheetAction(
              isDefaultAction: status == record.user.status,
              onPressed: () => Navigator.of(ctx).pop(status),
              child: Text(status.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('انصراف'),
        ),
      ),
    );
    if (selected == null || selected == record.user.status) return;

    try {
      await ref.read(usersRepositoryProvider).updateStatus(
            gymId: ref.read(currentGymIdProvider),
            id: record.user.id,
            status: selected,
          );
      _invalidate(ref, record.user.id);
    } on UsersException catch (e) {
      if (context.mounted) await _showMessage(context, e.message);
    }
  }

  Future<void> _changeKind(BuildContext context, WidgetRef ref) async {
    final selected = await showCupertinoModalPopup<PersonKind>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('تغییر نقش در باشگاه'),
        message: const Text(
          'با تغییر نقش، اطلاعات اختصاصی پروفایل فعلی جایگزین می‌شود.',
        ),
        actions: [
          for (final kind in PersonKind.values)
            CupertinoActionSheetAction(
              isDefaultAction: kind == record.kind,
              onPressed: () => Navigator.of(ctx).pop(kind),
              child: Text(kind.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('انصراف'),
        ),
      ),
    );
    if (selected == null || selected == record.kind) return;

    try {
      await ref.read(usersRepositoryProvider).changeKind(
            gymId: ref.read(currentGymIdProvider),
            id: record.user.id,
            kind: selected,
          );
      _invalidate(ref, record.user.id);
    } on UsersException catch (e) {
      if (context.mounted) await _showMessage(context, e.message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('حذف کاربر'),
        content: Text(
          'آیا از حذف «${record.user.fullName}» مطمئن هستید؟ این عملیات قابل بازگشت نیست.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('انصراف'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('حذف کاربر'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(usersRepositoryProvider).delete(
            gymId: ref.read(currentGymIdProvider),
            id: record.user.id,
          );
      _invalidate(ref, record.user.id);
      if (context.mounted) context.go(record.kind.listRoute);
    } on UsersException catch (e) {
      if (context.mounted) await _showMessage(context, e.message);
    }
  }

  void _invalidate(WidgetRef ref, UserId id) {
    ref.invalidate(userDetailProvider(id));
    ref.invalidate(coachesProvider);
    ref.invalidate(athletesProvider);
    for (final kind in PersonKind.values) {
      ref.invalidate(usersFeedProvider(kind));
    }
  }

  Future<void> _showMessage(BuildContext context, String message) =>
      showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          content: Text(message),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('باشه'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = record.user;
    final birth = u.birthDate;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            children: [
              UserAvatar(name: u.fullName, url: u.avatarUrl, size: 88),
              const SizedBox(height: AppSpacing.s3),
              Text(u.fullName, style: AppText.title),
              const SizedBox(height: AppSpacing.s2),
              StatusBadge(status: u.status),
              const SizedBox(height: AppSpacing.s1),
              Text(record.kind.label, style: AppText.caption),
            ],
          ),
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('اطلاعات تماس'),
          children: [
            InfoRow(label: 'موبایل', value: toPersianDigits(u.phone)),
            InfoRow(label: 'ایمیل', value: u.email ?? '—'),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('اطلاعات فردی'),
          children: [
            InfoRow(label: 'جنسیت', value: u.gender?.label ?? '—'),
            InfoRow(
              label: 'تاریخ تولد',
              value: birth == null
                  ? '—'
                  : '${formatJalaliLong(birth)} (${toPersianDigits('${ageFrom(birth)}')} سال)',
            ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: Text('نقش در باشگاه · ${record.kind.label}'),
          children: _roleRows(record.profile),
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('سوابق'),
          children: [
            InfoRow(label: 'تاریخ ثبت', value: formatJalaliLong(u.createdAt)),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('مدیریت حساب'),
          children: [
            _ManagementAction(
              icon: CupertinoIcons.person_crop_circle_badge_checkmark,
              title: 'تغییر نقش در باشگاه',
              subtitle: 'تبدیل به کارمند، مربی یا ورزشکار',
              onTap: () => _changeKind(context, ref),
            ),
            _ManagementAction(
              icon: CupertinoIcons.switch_camera,
              title: 'تغییر وضعیت حساب',
              subtitle: 'فعال، دعوت‌شده یا مسدود',
              onTap: () => _changeStatus(context, ref),
            ),
            _ManagementAction(
              icon: CupertinoIcons.trash,
              title: 'حذف کاربر',
              subtitle: 'حذف دائمی کاربر از باشگاه',
              destructive: true,
              onTap: () => _delete(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _roleRows(Profile p) => switch (p) {
        StaffProfile s => [
            InfoRow(label: 'سمت', value: s.role.label),
            InfoRow(label: 'شرح وظیفه', value: s.jobDescription),
            InfoRow(label: 'حقوق ماهانه', value: formatToman(s.monthlySalary)),
            InfoRow(
              label: 'ساعت کار هفتگی',
              value: '${toPersianDigits('${s.weeklyHours}')} ساعت',
            ),
            InfoRow(label: 'تاریخ استخدام', value: formatJalaliLong(s.hiredAt)),
          ],
        CoachProfile c => [
            InfoRow(label: 'تخصص‌ها', value: c.specialties.join('، ')),
          ],
        AthleteProfile a => [
            InfoRow(
              label: 'قد',
              value: '${toPersianDigits('${a.heightCm}')} سانتی‌متر',
            ),
            InfoRow(
              label: 'وزن',
              value: '${toPersianDigits('${a.weightKg}')} کیلوگرم',
            ),
            InfoRow(label: 'هدف تمرینی', value: a.goal),
          ],
        _ => const <Widget>[],
      };
}

class _ManagementAction extends StatelessWidget {
  const _ManagementAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.blue3;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.body.copyWith(color: color),
                  ),
                  Text(subtitle, style: AppText.caption),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_left,
              size: 15,
              color: AppColors.neutral3,
            ),
          ],
        ),
      ),
    );
  }
}
