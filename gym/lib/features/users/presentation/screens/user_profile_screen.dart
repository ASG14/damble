import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/utils/format.dart';
import '../../domain/models/athlete_profile.dart';
import '../../domain/models/coach_profile.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/staff_profile.dart';
import '../providers/users_providers.dart';
import '../widgets/info_row.dart';
import '../widgets/status_badge.dart';
import '../widgets/user_avatar.dart';

/// شناسنامه‌ی کاربر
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
          child: const Text('خطا در بارگذاری اطلاعات'),
        ),
        data: (record) => _ProfileBody(record: record),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.record});

  final PersonRecord record;

  @override
  Widget build(BuildContext context) {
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
                value: '${toPersianDigits('${a.heightCm}')} سانتی‌متر'),
            InfoRow(
                label: 'وزن',
                value: '${toPersianDigits('${a.weightKg}')} کیلوگرم'),
            InfoRow(label: 'هدف تمرینی', value: a.goal),
          ],
        _ => const <Widget>[],
      };
}
