import 'package:cupertino_ui/cupertino_ui.dart';
import '../design/app_tokens.dart';

/// انتخاب یک آیتم از فهرست با چرخ‌دنده‌ی iOS در پاپ‌آپ.
/// اگر کاربر انصراف دهد null برمی‌گرداند.
Future<T?> showItemPicker<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) labelOf,
}) {
  T selected = items.first;
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (ctx) => CupertinoPopupSurface(
      child: SizedBox(
        height: 300,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
              child: Row(
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('انصراف'),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: AppText.heading,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.of(ctx).pop(selected),
                    child: const Text('تأیید'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 36,
                onSelectedItemChanged: (i) => selected = items[i],
                children: [
                  for (final item in items)
                    Center(child: Text(labelOf(item))),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
