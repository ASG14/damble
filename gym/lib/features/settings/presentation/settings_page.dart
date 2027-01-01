import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/navigation/app_top_bar.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/app_alerts.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/info_row.dart';

/// تنظیمات: فهرست عمودی کارت‌های بسته. با لمس هر کارت، بخش آن باز می‌شود.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _clubName = TextEditingController(text: 'باشگاه دمبل');
  final _clubAddress = TextEditingController(text: 'تهران، خیابان نمونه');
  final _clubPhone = TextEditingController(text: '02188001234');
  final _clubEmail = TextEditingController(text: 'info@damble.ir');

  @override
  void dispose() {
    _clubName.dispose();
    _clubAddress.dispose();
    _clubPhone.dispose();
    _clubEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'تنظیمات'),
      child: ListView(
        padding: EdgeInsets.fromLTRB(0, navBarInset(context) + 12, 0, 32),
        children: [
          _SettingsCard(
            icon: CupertinoIcons.building_2_fill,
            title: 'مشخصات باشگاه',
            subtitle: 'نام، نشانی و تماس',
            child: _clubForm(),
          ),
          _SettingsCard(
            icon: CupertinoIcons.creditcard_fill,
            title: 'وضعیت اشتراک',
            subtitle: 'پلان و مدت اعتبار',
            child: _subscription(),
          ),
          _SettingsCard(
            icon: CupertinoIcons.paintbrush_fill,
            title: 'ظاهر و نمایش',
            subtitle: 'تم روشن، تاریک یا مطابق دستگاه',
            child: _appearance(),
          ),
          _SettingsCard(
            icon: CupertinoIcons.question_circle_fill,
            title: 'آموزش و سوالات متداول',
            subtitle: 'راهنما و پرسش‌ها',
            child: const _FaqList(),
          ),
        ],
      ),
    );
  }

  Widget _clubForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labeledField('نام باشگاه', _clubName),
          _labeledField('نشانی', _clubAddress, maxLines: 2),
          _labeledField('تلفن', _clubPhone, keyboardType: TextInputType.phone),
          _labeledField('ایمیل', _clubEmail, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: AppSpacing.s2),
          AppPrimaryButton(
            label: 'ذخیره تغییرات',
            onPressed: () => showAppMessage(context, 'مشخصات باشگاه ذخیره شد.'),
          ),
        ],
      );

  Widget _subscription() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const InfoRow(label: 'پلان', value: 'حرفه‌ای'),
          const InfoRow(label: 'تاریخ انقضا', value: '۱۴۰۶/۰۱/۳۰'),
          const InfoRow(label: 'وضعیت', value: 'فعال'),
          const SizedBox(height: AppSpacing.s2),
          const AppSecondaryButton(label: 'تمدید اشتراک (به‌زودی)'),
        ],
      );

  Widget _appearance() {
    final choice = ref.watch(appThemeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CupertinoSlidingSegmentedControl<AppThemeChoice>(
          groupValue: choice,
          onValueChanged: (v) {
            if (v != null) ref.read(appThemeProvider.notifier).state = v;
          },
          children: {
            for (final t in AppThemeChoice.values)
              t: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(t.label),
              ),
          },
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          'این تنظیم فقط روی این برنامه اثر دارد و مستقل از تم دستگاه است.',
          style: AppText.caption(context),
        ),
      ],
    );
  }

  Widget _labeledField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.caption(context)),
            const SizedBox(height: 4),
            CupertinoTextField(
              controller: controller,
              maxLines: maxLines,
              keyboardType: keyboardType,
            ),
          ],
        ),
      );
}

/// کارت قابل باز و بسته شدن. همیشه بسته شروع می‌شود.
class _SettingsCard extends StatefulWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  State<_SettingsCard> createState() => _SettingsCardState();
}

class _SettingsCardState extends State<_SettingsCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Row(
                  children: [
                    Icon(widget.icon, color: c.accent, size: 24),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.title, style: AppText.heading),
                          Text(widget.subtitle, style: AppText.caption(context)),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(CupertinoIcons.chevron_down,
                          size: 16, color: c.secondaryLabel),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: widget.child,
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// پرسش‌های متداول؛ هر پرسش با لمس باز و بسته می‌شود.
class _FaqList extends StatefulWidget {
  const _FaqList();

  @override
  State<_FaqList> createState() => _FaqListState();
}

class _FaqListState extends State<_FaqList> {
  static const _faqs = <(String, String)>[
    ('چطور کاربر جدید اضافه کنم؟',
        'از صفحه‌ی کاربران، تب نقش مورد نظر را انتخاب کنید و دکمه‌ی افزودن را بزنید. فرم در چند مرحله تکمیل می‌شود.'),
    ('حضور و غیاب را چطور ثبت کنم؟',
        'در صفحه‌ی کلاس‌ها، تب حضور و غیاب را باز کنید، کلاس و جلسه را انتخاب کنید و برای هر ورزشکار حاضر یا غایب را مشخص کنید. پس از ثبت نهایی امکان تغییر وجود ندارد.'),
    ('عنوان شغلی نیروها را چطور اضافه کنم؟',
        'در تب نیروهای خدماتی، با دکمه‌ی (+) کنار عنوان‌ها یک عنوان جدید بسازید. همین عنوان‌ها در فرم ثبت نیرو هم قابل انتخاب هستند.'),
    ('ظاهر برنامه چطور تنظیم می‌شود؟',
        'در بخش ظاهر و نمایش می‌توانید تم روشن یا تاریک را انتخاب کنید. گزینه‌ی مطابق دستگاه، تم گوشی یا کامپیوتر را دنبال می‌کند.'),
  ];

  int? _open;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      children: [
        for (var i = 0; i < _faqs.length; i++) ...[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = _open == i ? null : i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
              child: Row(
                children: [
                  Expanded(child: Text(_faqs[i].$1, style: AppText.body)),
                  Icon(
                    _open == i ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
                    size: 14,
                    color: c.secondaryLabel,
                  ),
                ],
              ),
            ),
          ),
          if (_open == i)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s2),
              child: Text(_faqs[i].$2, style: AppText.caption(context)),
            ),
        ],
      ],
    );
  }
}
