import '../../../../core/utils/format.dart';

/// اعتبارسنجی فرم کاربر. خروجی null یعنی معتبر، و متن یعنی پیام خطا.
abstract final class UserValidators {
  static String normalizePhone(String raw) =>
      toEnglishDigits(raw).replaceAll(RegExp(r'[\s\-]'), '');

  static String? fullName(String value) =>
      value.trim().length < 3 ? 'نام باید حداقل ۳ حرف باشد.' : null;

  static String? phone(String value) =>
      RegExp(r'^09\d{9}$').hasMatch(normalizePhone(value))
          ? null
          : 'شماره موبایل معتبر نیست.';

  static String? nationalCode(String value) =>
      RegExp(r'^\d{10}$').hasMatch(toEnglishDigits(value).trim())
          ? null
          : 'کد ملی باید ۱۰ رقم باشد.';

  static String? email(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;
    return RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v)
        ? null
        : 'ایمیل معتبر نیست.';
  }

  static String? number(String value,
      {required String label, bool required = false, int min = 0, int? max}) {
    final v = toEnglishDigits(value).trim();
    if (v.isEmpty) return required ? '$label را وارد کنید.' : null;
    final n = int.tryParse(v);
    if (n == null || n < min || (max != null && n > max)) {
      return '$label نامعتبر است.';
    }
    return null;
  }
}
