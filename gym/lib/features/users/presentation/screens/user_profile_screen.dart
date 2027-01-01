import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_top_bar.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/models/athlete_profile.dart';
import '../../domain/models/coach_profile.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/profile_section.dart';
import '../../domain/models/staff_profile.dart';
import '../../domain/repositories/users_repository.dart';
import '../providers/users_feed_controller.dart';
import '../providers/users_providers.dart';
import '../widgets/status_badge.dart';
import '../widgets/user_avatar.dart';
import '../wizards/user_wizard.dart';

/// شناسنامه: لیست عمودی کارت بخش‌ها و عملیات مدیریتی.
class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key, required this.id});

  final UserId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(userDetailProvider(id));

    return CupertinoPageScaffold(
      navigationBar: appTopBar(
        context,
        title: 'شناسنامه',
        action: detail.valueOrNull == null
            ? null
            : CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => showWizardSheet<bool>(
                  context,
                  builder: (_) => UserWizard(editing: detail.requireValue),
                ),
                child: const Text('ویرایش'),
              ),
      ),
      child: SafeArea(
        child: detail.when(
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (e, _) => Center(
            child: Text(
              e is UsersException ? e.message : 'خطا در بارگذاری اطلاعات',
              style: AppText.caption(context),
            ),
          ),
          data: (record) => _ProfileBody(record: record),
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.record});

  final PersonRecord record;

  /// بخش‌های نمایش‌داده‌شده بر اساس نقش کاربر
  List<ProfileSection> get _sections => [
        ProfileSection.general,
        if (record.profile is AthleteProfile || record.profile is CoachProfile)
          ProfileSection.athlete,
        if (record.profile is CoachProfile || record.profile is StaffProfile)
          ProfileSection.job,
      ];

  String _sectionTitle(ProfileSection s) => switch (s) {
        ProfileSection.general => 'اطلاعات کاربری',
        ProfileSection.athlete => 'اطلاعات ورزشی',
        ProfileSection.job => record.profile is CoachProfile
            ? 'اطلاعات شغلی مربی'
            : 'اطلاعات شغلی',
      };

  String _sectionSummary(ProfileSection s) => switch (s) {
        ProfileSection.general => toPersianDigits(record.user.phone),
        ProfileSection.athlete => switch (record.profile) {
            AthleteProfile p =>
              '${toPersianDigits('${p.info.heightCm}')} سانتی‌متر · ${toPersianDigits('${p.info.weightKg}')} کیلوگرم',
            CoachProfile p =>
              '${toPersianDigits('${p.athlete.heightCm}')} سانتی‌متر · ${toPersianDigits('${p.athlete.weightKg}')} کیلوگرم',
            _ => '',
          },
        ProfileSection.job => switch (record.profile) {
            StaffProfile p => p.jobTitle,
            CoachProfile p => formatToman(p.job.fixedIncome),
            _ => '',
          },
      };

  IconData _sectionIcon(ProfileSection s) => switch (s) {
        ProfileSection.general => CupertinoIcons.person_crop_rectangle,
        ProfileSection.athlete => CupertinoIcons.heart,
        ProfileSection.job => CupertinoIcons.briefcase,
      };

  Future<void> _changeStatus(BuildContext context, WidgetRef ref) async {
    final selected = await showCupertinoModalPopup<UserStatus>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('تغییر وضعیت حساب'),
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
      if (context.mounted) await showAppMessage(context, e.message);
    }
  }

  Future<void> _changeKind(BuildContext context, WidgetRef ref) async {
    final selected = await showCupertinoModalPopup<PersonKind>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('تغییر نقش در باشگاه'),
        message: const Text(
          'با تغییر نقش، اطلاعات اختصاصی نقش فعلی حذف می‌شود و اطلاعات کاربری حفظ می‌شود.',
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
      if (context.mounted) await showAppMessage(context, e.message);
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
      if (context.mounted) await showAppMessage(context, e.message);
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = record.user;
    return ListView(
      padding: EdgeInsets.only(top: navBarInset(context), bottom: AppSpacing.s8),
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
              Text(record.kind.label, style: AppText.caption(context)),
            ],
          ),
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('بخش‌های شناسنامه'),
          children: [
            for (final s in _sections)
              CupertinoListTile(
                onTap: () => context.push(
                    '/users/profile/${u.id.value}/section/${s.code}'),
                leading: Icon(_sectionIcon(s),
                    color: AppColors.of(context).accent, size: 22),
                title: Text(_sectionTitle(s)),
                subtitle: Text(_sectionSummary(s),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(context)),
                trailing: const CupertinoListTileChevron(),
              ),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('مدیریت حساب'),
          children: [
            _action(
              context,
              icon: CupertinoIcons.person_crop_circle_badge_checkmark,
              title: 'تغییر نقش در باشگاه',
              subtitle: 'تبدیل به نیروی خدماتی، مربی یا ورزشکار',
              onTap: () => _changeKind(context, ref),
            ),
            _action(
              context,
              icon: CupertinoIcons.switch_camera,
              title: 'تغییر وضعیت حساب',
              subtitle: 'فعال، دعوت‌شده یا مسدود',
              onTap: () => _changeStatus(context, ref),
            ),
            _action(
              context,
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

  Widget _action(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final c = AppColors.of(context);
    final color = destructive ? c.danger : c.accent;
    return CupertinoListTile(
      onTap: onTap,
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        title,
        style: destructive ? TextStyle(color: c.danger) : null,
      ),
      subtitle: Text(subtitle, style: AppText.caption(context)),
      trailing: const CupertinoListTileChevron(),
    );
  }
}
