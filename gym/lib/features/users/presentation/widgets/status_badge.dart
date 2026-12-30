import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/domain/user/user.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final UserStatus status;

  Color get _color => switch (status) {
        UserStatus.active => AppColors.success,
        UserStatus.invited => AppColors.warning,
        UserStatus.suspended => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: AppText.caption
            .copyWith(color: _color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
