enum PersonKind {
  staff('staff', 'نیروهای خدماتی', 'نیروی خدماتی', '/users/staff'),
  coach('coach', 'مربیان', 'مربی', '/users/coaches'),
  athlete('athlete', 'ورزشکاران', 'ورزشکار', '/users/athletes');

  const PersonKind(this.code, this.pluralLabel, this.label, this.listRoute);

  final String code;
  final String pluralLabel;
  final String label;
  final String listRoute;

  static PersonKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}
