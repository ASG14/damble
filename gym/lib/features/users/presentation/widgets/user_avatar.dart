import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../core/design/app_tokens.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.url, this.size = 44});

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '؟' : trimmed.substring(0, 1);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: c.accentSoft,
      child: Text(
        initial,
        style: AppText.heading
            .copyWith(color: c.accent, fontSize: size * 0.4),
      ),
    );

    if (url == null) return ClipOval(child: fallback);
    return ClipOval(
      child: Image.network(
        url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}
