import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/date/jalali.dart';
import '../../../../core/navigation/app_top_bar.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/profile.dart';
import '../../../../core/domain/user/user.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/models/athlete_info.dart';
import '../../domain/models/athlete_profile.dart';
import '../../domain/models/coach_profile.dart';
import '../../domain/models/job_info.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/profile_section.dart';
import '../../domain/models/staff_profile.dart';
import '../providers/users_providers.dart';
import '../wizards/user_wizard.dart';

/// صفحه‌ی اطلاعات کامل یک بخش از شناسنامه.
class ProfileSectionScreen extends ConsumerWidget {
  const ProfileSectionScreen({
    super.key,
    required this.id,
    required this.section,
  });

  final UserId id;
  final ProfileSection section;

  String _title(ProfileSection s) => switch (s) {
        ProfileSection.general => 'اطلاعات کاربری',
        ProfileSection.athlete => 'اطلاعات ورزشی',
        ProfileSection.job => 'اطلاعات شغلی',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(userDetailProvider(id));
    return CupertinoPageScaffold(
      navigationBar: appTopBar(
        context,
        title: _title(section),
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
          error: (_, __) => Center(
            child: Text('خطا در دریافت اطلاعات', style: AppText.caption(context)),
          ),
          data: (record) => ListView(
            padding: EdgeInsets.only(top: navBarInset(context), bottom: AppSpacing.s8),
            children: switch (section) {
              ProfileSection.general => _general(record.user),
              ProfileSection.athlete => _athlete(context, record),
              ProfileSection.job => _job(record),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _general(User u) => [
        CupertinoListSection.insetGrouped(
          header: const Text('هویت'),
          children: [
            InfoRow(label: 'نام و نام خانوادگی', value: u.fullName),
            InfoRow(label: 'کد ملی', value: toPersianDigits(u.nationalCode ?? '—')),
            InfoRow(label: 'جنسیت', value: u.gender?.label ?? '—'),
            InfoRow(
                label: 'تاریخ تولد',
                value: u.birthDate == null ? '—' : formatJalaliLong(u.birthDate!)),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('تماس و نشانی'),
          children: [
            InfoRow(label: 'موبایل', value: toPersianDigits(u.phone)),
            InfoRow(label: 'ایمیل', value: u.email ?? '—'),
            InfoRow(label: 'استان', value: u.province ?? '—'),
            InfoRow(label: 'شهر', value: u.city ?? '—'),
            InfoRow(label: 'نشانی منزل', value: u.address ?? '—'),
          ],
        ),
        CupertinoListSection.insetGrouped(
          header: const Text('سوابق'),
          children: [
            InfoRow(label: 'وضعیت حساب', value: u.status.label),
            InfoRow(label: 'تاریخ ثبت', value: formatJalaliLong(u.createdAt)),
          ],
        ),
      ];

  AthleteInfo? _athleteOf(Profile p) => switch (p) {
        AthleteProfile a => a.info,
        CoachProfile c => c.athlete,
        _ => null,
      };

  JobInfo? _jobOf(Profile p) => switch (p) {
        StaffProfile s => s.job,
        CoachProfile c => c.job,
        _ => null,
      };

  List<Widget> _athlete(BuildContext context, PersonRecord record) {
    final a = _athleteOf(record.profile);
    if (a == null) return const <Widget>[];
    return [
      CupertinoListSection.insetGrouped(
        header: const Text('مشخصات بدنی'),
        children: [
          InfoRow(label: 'قد', value: '${toPersianDigits('${a.heightCm}')} سانتی‌متر'),
          InfoRow(label: 'وزن', value: '${toPersianDigits('${a.weightKg}')} کیلوگرم'),
        ],
      ),
      CupertinoListSection.insetGrouped(
        header: const Text('سوابق پزشکی'),
        children: [
          InfoRow(label: 'سابقه بیماری', value: a.hasIllness ? 'بله' : 'خیر'),
          if (a.hasIllness)
            InfoRow(label: 'توضیح بیماری', value: a.illnessNote.isEmpty ? '—' : a.illnessNote),
          InfoRow(label: 'سابقه جراحی', value: a.hasSurgery ? 'بله' : 'خیر'),
          if (a.hasSurgery)
            InfoRow(label: 'توضیح جراحی', value: a.surgeryNote.isEmpty ? '—' : a.surgeryNote),
        ],
      ),
      CupertinoListSection.insetGrouped(
        header: const Text('بیمه ورزشی'),
        footer: const Text('استعلام از سامانه‌ی وزارت ورزش در نسخه‌های بعدی فعال می‌شود.'),
        children: [
          InfoRow(label: 'وضعیت بیمه', value: a.insurance.label),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: const AppSecondaryButton(label: 'استعلام بیمه (به‌زودی)'),
          ),
        ],
      ),
      CupertinoListSection.insetGrouped(
        header: const Text('رشته‌های فعالیت'),
        children: [
          InfoRow(
            label: 'رشته‌ها',
            value: a.disciplines.isEmpty ? '—' : a.disciplines.join('، '),
          ),
        ],
      ),
    ];
  }

  List<Widget> _job(PersonRecord record) {
    final p = record.profile;
    final j = _jobOf(p);
    if (j == null) return const <Widget>[];
    final staff = p is StaffProfile ? p : null;
    return [
      CupertinoListSection.insetGrouped(
        header: const Text('جایگاه'),
        children: [
          if (staff != null)
            InfoRow(label: 'عنوان شغلی', value: staff.jobTitle),
          if (staff != null)
            InfoRow(
                label: 'تاریخ استخدام',
                value: formatJalaliLong(staff.hiredAt)),
        ],
      ),
      CupertinoListSection.insetGrouped(
        header: const Text('سابقه و مدارک'),
        children: [
          InfoRow(
              label: 'سابقه‌ی حرفه‌ای',
              value: j.professionalHistory.isEmpty ? '—' : j.professionalHistory),
          InfoRow(
              label: 'مدارک تحصیلی',
              value: j.educationDocs.isEmpty ? '—' : j.educationDocs.join('، ')),
          InfoRow(
              label: 'مدارک حرفه‌ای',
              value: j.professionalDocs.isEmpty ? '—' : j.professionalDocs.join('، ')),
        ],
      ),
      CupertinoListSection.insetGrouped(
        header: const Text('دستمزد'),
        children: [
          InfoRow(label: 'درآمد ثابت', value: formatToman(j.fixedIncome)),
          InfoRow(label: 'کمیسیون', value: '${toPersianDigits('${j.commissionPercent}')} درصد'),
        ],
      ),
    ];
  }
}
