import 'package:cupertino_ui/cupertino_ui.dart';
import '../design/app_tokens.dart';

/// دکمه‌ی اصلی اقدام (افزودن و …) با رنگ تأکیدی تم.
class AppAddButton extends StatelessWidget {
  const AppAddButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = CupertinoIcons.add,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return CupertinoButton(
      color: c.accent,
      borderRadius: BorderRadius.circular(AppRadius.control),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: c.onAccent),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppText.body.copyWith(
              color: c.onAccent,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
