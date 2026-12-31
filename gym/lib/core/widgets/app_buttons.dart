import 'package:cupertino_ui/cupertino_ui.dart';
import '../design/app_tokens.dart';

/// دکمه‌ی اصلی تمام‌عرض با رنگ تأکیدی تم.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        color: c.accent,
        disabledColor: c.tertiaryLabel,
        borderRadius: BorderRadius.circular(AppRadius.control),
        padding: const EdgeInsets.symmetric(vertical: 12),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: c.onAccent),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppText.body.copyWith(
                color: c.onAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// دکمه‌ی ثانویه‌ی تمام‌عرض (مثلاً «قبلی»)
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        color: c.fill,
        borderRadius: BorderRadius.circular(AppRadius.control),
        padding: const EdgeInsets.symmetric(vertical: 12),
        onPressed: onPressed,
        child: Text(
          label,
          style: AppText.body.copyWith(
            color: c.label,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
