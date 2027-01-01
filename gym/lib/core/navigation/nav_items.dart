import 'package:cupertino_ui/cupertino_ui.dart';

/// ساختار ناوبری اصلی. ترتیب همین‌جا تعیین می‌شود.
final class NavItem {
  const NavItem({
    required this.label,
    required this.icon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final String path;
}

const navItems = <NavItem>[
  NavItem(
      label: 'داشبورد',
      icon: CupertinoIcons.square_grid_2x2,
      path: '/dashboard'),
  NavItem(label: 'کاربران', icon: CupertinoIcons.person_2, path: '/users'),
  NavItem(label: 'کلاس‌ها', icon: CupertinoIcons.calendar, path: '/classes'),
  NavItem(
      label: 'حسابداری',
      icon: CupertinoIcons.money_dollar_circle,
      path: '/accounting'),
  NavItem(label: 'تنظیمات', icon: CupertinoIcons.settings, path: '/settings'),
];
