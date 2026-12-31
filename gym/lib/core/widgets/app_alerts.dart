import 'package:cupertino_ui/cupertino_ui.dart';

/// نمایش یک پیام ساده با دکمه‌ی «باشه»
Future<void> showAppMessage(BuildContext context, String message) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('باشه'),
        ),
      ],
    ),
  );
}
