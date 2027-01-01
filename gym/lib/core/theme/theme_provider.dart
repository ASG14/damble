import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// حالت نمایش برنامه. «مطابق دستگاه» یعنی تم از تنظیمات گوشی یا کامپیوتر خوانده شود.
enum AppThemeChoice {
  system('مطابق دستگاه'),
  light('روشن'),
  dark('تاریک');

  const AppThemeChoice(this.label);
  final String label;

  /// null یعنی تبعیت از دستگاه
  Brightness? get brightness => switch (this) {
        AppThemeChoice.system => null,
        AppThemeChoice.light => Brightness.light,
        AppThemeChoice.dark => Brightness.dark,
      };
}

final appThemeProvider =
    StateProvider<AppThemeChoice>((ref) => AppThemeChoice.system);
