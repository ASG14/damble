import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/navigation/app_top_bar.dart';
import '../../../core/widgets/app_alerts.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/info_row.dart';

enum _SettingsSection { club, subscription, appearance, help }

/// تنظیمات: لیست افقی کارت بخش‌ها و محتوای بخش انتخاب‌شده در پایین.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  _SettingsSection _selected = _SettingsSection.club;

  final _clubName = TextEditingController(text: 'باشگاه دمبل');
  final _clubAddress = TextEditingController(text: 'تهران، خیابان نمونه');
  final _clubPhone = TextEditingController(text: '02188001234');
  final _clubEmail = TextEditingController(text: 'info@damble.ir');

  int? _openFaq;

  static const _faqs = <(String, String)>[
    ('چطور کاربر جدید اضافه کنم؟',
        'از صفحه‌ی کاربران، تب نقش مورد نظر را انتخاب کنید و دکمه‌ی افزودن را بزنید. فرم در چند مرحله تکمیل می‌شود.'),
    ('حضور و غیاب را چطور ثبت کنم؟',
        'در صفحه‌ی کلاس‌ها، تب حضور و غیاب را باز کنید، کلاس و جلسه را انتخاب کنید و برای هر ورزشکار حاضر یا غایب را مشخص کنید. پس از ثبت نهایی امکان تغییر وجود ندارد.'),
    ('چرا بعضی کارت‌ها وضعیت به‌زودی دارند؟',
        'این بخش‌ها در نسخه‌های بعدی فعال می‌شوند؛ مانند استعلام بیمه ورزشی و آمار فروش.'),
    ('ظاهر برنامه چطور تنظیم می‌شود؟',
        'تم روشن یا تاریک از تنظیمات دستگاه شما پیروی می‌کند و نیازی به تنظیم جداگانه نیست.'),
  ];

  @override
  void dispose() {
    _clubName.dispose();
    _clubAddress.dispose();
    _clubPhone.dispose();
    _clubEmail.dispose();
    super.dispose();
  }

  String _title(_SettingsSection s) => switch (s) {
        _SettingsSection.club => 'مشخصات باشگاه',
        _SettingsSection.subscription => 'وضعیت اشتراک',
        _SettingsSection.appearance => 'ظاهر و نمایش',
        _SettingsSection.help => 'آموزش و سوالات متداول',
      };

  String _subtitle(_SettingsSection s) => switch (s) {
        _SettingsSection.club => 'نام، نشانی و تماس',
        _SettingsSection.subscription => 'پلان و مدت اعتبار',
        _SettingsSection.appearance => 'تم و نمایش',
        _SettingsSection.help => 'راهنما و پرسش‌ها',
      };

  IconData _icon(_SettingsSection s) => switch (s) {
        _SettingsSection.club => CupertinoIcons.building_2_fill,
        _SettingsSection.subscription => CupertinoIcons.creditcard_fill,
        _SettingsSection.appearance => CupertinoIcons.paintbrush_fill,
        _SettingsSection.help => CupertinoIcons.question_circle_fill,
      };

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'تنظیمات'),
      child: ListView(
        padding: const EdgeInsets.only(top: AppSpacing.s2, bottom: AppSpacing.s8),
        children: [
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _SettingsSection.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final section = _SettingsSection.values[i];
                return _SectionCard(
                  icon: _icon(section),
                  title: _title(section),
                  subtitle: _subtitle(section),
                  selected: _selected == section,
                  onTap: () => setState(() => _selected = section),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          switch (_selected) {
            _SettingsSection.club => _club(),
            _SettingsSection.subscription => _subscription(),
            _SettingsSection.appearance => _appearance(),
            _SettingsSection.help => _help(),
          },
        ],
      ),
    );
  }

  Widget _club() => Column(
        children: [
          CupertinoFormSection.insetGrouped(
            header: const Text('مشخصات باشگاه'),
            children: [
              CupertinoTextFormFieldRow(
                prefix: const Text('نام باشگاه'),
                controller: _clubName,
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('نشانی'),
                controller: _clubAddress,
                maxLines: 2,
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('تلفن'),
                controller: _clubPhone,
                keyboardType: TextInputType.phone,
              ),
              CupertinoTextFormFieldRow(
                prefix: const Text('ایمیل'),
                controller: _clubEmail,
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: AppPrimaryButton(
              label: 'ذخیره تغییرات',
              onPressed: () => showAppMessage(context, 'مشخصات باشگاه ذخیره شد.'),
            ),
          ),
        ],
      );

  Widget _subscription() => CupertinoListSection.insetGrouped(
        header: const Text('اشتراک فعلی'),
        footer: const Text('تمدید و تغییر پلان در نسخه‌های بعدی فعال می‌شود.'),
        children: [
          const InfoRow(label: 'پلان', value: 'حرفه‌ای'),
          const InfoRow(label: 'تاریخ انقضا', value: '۱۴۰۶/۰۱/۳۰'),
          const InfoRow(label: 'وضعیت', value: 'فعال'),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: const AppSecondaryButton(label: 'تمدید اشتراک (به‌زودی)'),
          ),
        ],
      );

  Widget _appearance() => CupertinoListSection.insetGrouped(
        header: const Text('نمایش'),
        footer: const Text('تم روشن و تاریک مطابق تنظیمات دستگاه شماست.'),
        children: const [
          InfoRow(label: 'تم', value: 'مطابق دستگاه'),
          InfoRow(label: 'زبان', value: 'فارسی'),
        ],
      );

  Widget _help() => CupertinoListSection.insetGrouped(
        header: const Text('سوالات متداول'),
        children: [
          for (var i = 0; i < _faqs.length; i++) ...[
            CupertinoListTile(
              onTap: () => setState(() => _openFaq = _openFaq == i ? null : i),
              title: Text(_faqs[i].$1),
              trailing: Icon(
                _openFaq == i
                    ? CupertinoIcons.chevron_up
                    : CupertinoIcons.chevron_down,
                size: 16,
                color: AppColors.of(context).secondaryLabel,
              ),
            ),
            if (_openFaq == i)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(_faqs[i].$2, style: AppText.body),
              ),
          ],
        ],
      );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(AppSpacing.s3),
        decoration: BoxDecoration(
          color: selected ? c.accentSoft : c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? c.accent : const Color(0x00000000),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: c.accent, size: 26),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppText.heading.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(subtitle,
                    style: AppText.caption(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
