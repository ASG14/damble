import 'package:cupertino_ui/cupertino_ui.dart';
import '../design/app_tokens.dart';

/// یک ردیف برچسب-مقدار در لیست‌های iOS (شناسنامه، جزئیات کلاس و …)
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      title: Text(label, style: AppText.caption(context)),
      additionalInfo: Text(value, style: AppText.body),
    );
  }
}
