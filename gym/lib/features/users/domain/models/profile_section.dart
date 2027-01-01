/// بخش‌های شناسنامه. هر کاربر بخش «اطلاعات کاربری» را دارد و بقیه بسته به نقش اضافه می‌شوند.
enum ProfileSection {
  general('general'),
  athlete('athlete'),
  job('job');

  const ProfileSection(this.code);
  final String code;

  static ProfileSection fromCode(String code) =>
      values.firstWhere((s) => s.code == code);
}
