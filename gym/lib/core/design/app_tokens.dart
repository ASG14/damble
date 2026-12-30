import 'package:flutter/widgets.dart';

/// منبع واحد استایل. خارج از این فایل رنگ یا فونت ثابت نوشته نمی‌شود.
abstract final class AppColors {
  static const blue1 = Color(0xFFE3F2FD);
  static const blue3 = Color(0xFF1E88E5);
  static const blue4 = Color(0xFF0D47A1);
  static const neutral1 = Color(0xFFFFFFFF);
  static const neutral2 = Color(0xFFF2F2F7);
  static const neutral3 = Color(0xFF8E8E93);
  static const neutral4 = Color(0xFF1C1C1E);
  static const separator = Color(0xFFD1D1D6);
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);
  static const error = Color(0xFFC62828);
}

abstract final class AppText {
  static const _family = 'Vazirmatn';

  static const title = TextStyle(
      fontFamily: _family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: AppColors.neutral4);
  static const heading = TextStyle(
      fontFamily: _family,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: AppColors.neutral4);
  static const body = TextStyle(
      fontFamily: _family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.neutral4);
  static const caption = TextStyle(
      fontFamily: _family,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.neutral3);
}

abstract final class AppSpacing {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
}
