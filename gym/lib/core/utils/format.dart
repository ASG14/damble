const _fa = '۰۱۲۳۴۵۶۷۸۹';
const _ar = '٠١٢٣٤٥٦٧٨٩';

String toEnglishDigits(String input) {
  var out = input;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(_fa[i], '$i').replaceAll(_ar[i], '$i');
  }
  return out;
}

String toPersianDigits(String input) =>
    input.replaceAllMapped(RegExp(r'\d'), (m) => _fa[int.parse(m[0]!)]);

/// مثال: 1200000 → ۱٬۲۰۰٬۰۰۰ تومان
String formatToman(int amount) {
  final grouped = amount.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]}٬',
      );
  return '${toPersianDigits(grouped)} تومان';
}
