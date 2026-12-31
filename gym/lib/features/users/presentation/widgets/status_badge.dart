import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final UserStatus status;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final color = switch (status) {
      UserStatus.active => c.success,
      UserStatus.invited => c.warning,
      UserStatus.suspended => c.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        status.label,
        style: AppText.caption(context)
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
