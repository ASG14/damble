import 'package:cupertino_ui/cupertino_ui.dart';
import '../design/app_tokens.dart';
import '../utils/format.dart';
import 'app_buttons.dart';

/// نمایش یک فرایند چندمرحله‌ای در پاپ‌آپ (تقریباً تمام صفحه‌ی پایین).
Future<T?> showWizardSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (ctx) => Container(
      height: MediaQuery.sizeOf(ctx).height * 0.92,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.of(ctx).background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: builder(ctx),
    ),
  );
}

/// قاب مشترک مراحل: نوار بالا، نشانگر پیشرفت، محتوای مرحله و دکمه‌های قبلی/بعدی.
class WizardChrome extends StatelessWidget {
  const WizardChrome({
    super.key,
    required this.title,
    required this.step,
    required this.total,
    required this.child,
    required this.nextLabel,
    required this.onNext,
    this.onBack,
    this.busy = false,
  });

  final String title;
  final int step;
  final int total;
  final Widget child;
  final String nextLabel;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        middle: Text(title),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < total; i++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: EdgeInsetsDirectional.only(
                              end: i < total - 1 ? 4 : 0,
                            ),
                            decoration: BoxDecoration(
                              color: i <= step ? c.accent : c.fill,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'مرحله ${toPersianDigits('${step + 1}')} از ${toPersianDigits('$total')}',
                    style: AppText.caption(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: AppSpacing.s2, bottom: AppSpacing.s4),
                child: child,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (onBack != null) ...[
                    Expanded(child: AppSecondaryButton(label: 'قبلی', onPressed: onBack)),
                    const SizedBox(width: AppSpacing.s3),
                  ],
                  Expanded(
                    child: AppPrimaryButton(
                      label: busy ? 'در حال ثبت…' : nextLabel,
                      onPressed: busy ? null : onNext,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
