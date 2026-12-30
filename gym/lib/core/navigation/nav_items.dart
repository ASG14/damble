import 'package:cupertino_ui/cupertino_ui.dart';

/// ساختار ناوبری اصلی. ترتیب همین‌جا تعیین می‌شود.
final class NavItem {
  const NavItem({
    required this.label,
    required this.icon,
    required this.path,
    this.children = const [],
  });

  final String label;
  final IconData icon;
  final String path;
  final List<NavItem> children;
}

const navItems = <NavItem>[
  NavItem(
      label: 'داشبورد',
      icon: CupertinoIcons.square_grid_2x2,
      path: '/dashboard'),
  NavItem(
    label: 'کاربران',
    icon: CupertinoIcons.person_2,
    path: '/users',
    children: [
      NavItem(
          label: 'کارکنان باشگاه',
          icon: CupertinoIcons.briefcase,
          path: '/users/staff'),
      NavItem(
          label: 'مربیان',
          icon: CupertinoIcons.sportscourt,
          path: '/users/coaches'),
      NavItem(
          label: 'ورزشکاران',
          icon: CupertinoIcons.person,
          path: '/users/athletes'),
    ],
  ),
  NavItem(
      label: 'دوره‌ها و کلاس‌ها',
      icon: CupertinoIcons.calendar,
      path: '/classes'),
  NavItem(
      label: 'حضور و غیاب',
      icon: CupertinoIcons.check_mark_circled,
      path: '/attendance'),
  NavItem(label: 'تنظیمات', icon: CupertinoIcons.settings, path: '/settings'),
];
