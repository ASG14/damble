import 'package:cupertino_ui/cupertino_ui.dart';

/// پالت رنگ یکپارچه‌ی اپ. رنگ‌ها همان رنگ‌های سیستمی iOS هستند
/// و بر اساس تم دستگاه (روشن/تاریک) انتخاب می‌شوند.
/// خارج از این فایل هیچ رنگ ثابتی نوشته نمی‌شود؛ همیشه از AppColors.of(context) استفاده کنید.
final class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.separator,
    required this.fill,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// پس‌زمینه‌ی صفحه (systemGroupedBackground)
  final Color background;

  /// سطح کارت‌ها و سایدبار (secondarySystemGroupedBackground)
  final Color surface;

  /// متن اصلی
  final Color label;

  /// متن فرعی و برچسب‌ها
  final Color secondaryLabel;

  /// متن کم‌اهمیت و placeholder
  final Color tertiaryLabel;

  final Color separator;

  /// پس‌زمینه‌ی دکمه‌ها و تگ‌های خنثی
  final Color fill;

  /// رنگ تأکیدی (دکمه‌ها، آیکن‌های فعال)
  final Color accent;

  /// پس‌زمینه‌ی ملایم تأکیدی (آیتم انتخاب‌شده)
  final Color accentSoft;

  /// متن و آیکن روی پس‌زمینه‌ی تأکیدی
  final Color onAccent;

  final Color success;
  final Color warning;
  final Color danger;
}

abstract final class AppColors {
  static const light = AppPalette(
    background: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    label: Color(0xFF000000),
    secondaryLabel: Color(0x993C3C43),
    tertiaryLabel: Color(0x4D3C3C43),
    separator: Color(0x493C3C43),
    fill: Color(0x33787880),
    accent: Color(0xFF007AFF),
    accentSoft: Color(0x1F007AFF),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF248A3D),
    warning: Color(0xFFC93400),
    danger: Color(0xFFD70015),
  );

  static const dark = AppPalette(
    background: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0x99EBEBF5),
    tertiaryLabel: Color(0x4DEBEBF5),
    separator: Color(0xFF38383A),
    fill: Color(0x5C787880),
    accent: Color(0xFF0A84FF),
    accentSoft: Color(0x290A84FF),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF30D158),
    warning: Color(0xFFFF9F0A),
    danger: Color(0xFFFF453A),
  );

  /// پالت فعال بر اساس تم دستگاه یا تم CupertinoApp
  static AppPalette of(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark ? dark : light;
}

/// متن‌ها رنگ ثابت ندارند تا از رنگ متن پیش‌فرض تم (label) پیروی کنند.
/// فقط متن‌های فرعی با AppText.caption(context) رنگ خاکستری می‌گیرند.
abstract final class AppText {
  static const _family = 'Vazirmatn';

  static const title = TextStyle(
      fontFamily: _family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.3);

  static const heading = TextStyle(
      fontFamily: _family,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.4);

  static const body = TextStyle(
      fontFamily: _family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.5);

  static const _caption = TextStyle(
      fontFamily: _family,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5);

  static TextStyle caption(BuildContext context) =>
      _caption.copyWith(color: AppColors.of(context).secondaryLabel);
}

abstract final class AppSpacing {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
}

abstract final class AppRadius {
  static const card = 12.0;
  static const control = 10.0;
  static const chip = 8.0;
}
