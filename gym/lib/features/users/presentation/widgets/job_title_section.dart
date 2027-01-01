import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/widgets/app_alerts.dart';
import '../providers/job_titles_provider.dart';

/// سکشن افقی عناوین شغلی با دکمه‌ی (+) برای افزودن عنوان جدید.
/// در فهرست نیروها فیلتر است (allowAll) و در فرم ثبت کاربر انتخاب عنوان.
class JobTitleSection extends ConsumerWidget {
  const JobTitleSection({
    super.key,
    required this.selected,
    required this.onSelected,
    this.allowAll = false,
    this.header = 'عناوین شغلی',
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  /// اگر true باشد، چیپ «همه» هم نمایش داده می‌شود و null یعنی بدون فیلتر.
  final bool allowAll;
  final String header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final titles = ref.watch(jobTitlesProvider);
    final items = <String?>[if (allowAll) null, ...titles];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(header, style: AppText.heading),
          ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              if (i == items.length) {
                return CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 40),
                  borderRadius: BorderRadius.circular(20),
                  color: c.accentSoft,
                  onPressed: () => _addTitle(context, ref),
                  child: Icon(CupertinoIcons.add, color: c.accent, size: 20),
                );
              }
              final title = items[i];
              final isSelected = title == selected;
              return CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                minimumSize: Size.zero,
                borderRadius: BorderRadius.circular(20),
                color: isSelected ? c.accent : c.fill,
                onPressed: () => onSelected(title),
                child: Text(
                  title ?? 'همه',
                  style: AppText.body.copyWith(
                    fontSize: 14,
                    color: isSelected ? c.onAccent : c.label,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _addTitle(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showCupertinoDialog<String>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('عنوان شغلی جدید'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'مثلاً نظافتچی',
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('افزودن'),
          ),
        ],
      ),
    );
    final trimmed = name?.trim() ?? '';
    controller.dispose();
    if (trimmed.isEmpty) return;

    final current = ref.read(jobTitlesProvider);
    if (trimmed.length < 2) {
      if (context.mounted) await showAppMessage(context, 'عنوان شغلی باید حداقل ۲ حرف باشد.');
      return;
    }
    if (current.contains(trimmed)) {
      if (context.mounted) await showAppMessage(context, 'این عنوان شغلی قبلاً ثبت شده است.');
      return;
    }
    ref.read(jobTitlesProvider.notifier).state = [...current, trimmed];
    // در فرم انتخاب، عنوان تازه‌ساخته بلافاصله انتخاب می‌شود.
    if (!allowAll) onSelected(trimmed);
  }
}
