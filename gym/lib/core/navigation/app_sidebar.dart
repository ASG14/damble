import 'package:cupertino_ui/cupertino_ui.dart';
import '../design/app_tokens.dart';
import 'nav_items.dart';

class AppSidebar extends StatefulWidget {
  const AppSidebar({super.key, required this.location, required this.onSelect});

  final String location;
  final ValueChanged<String> onSelect;

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  final _collapsed = <String>{};

  bool _isActive(String path) =>
      widget.location == path || widget.location.startsWith('$path/');

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.neutral1,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s3),
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.s2),
              child: Text('مدیریت باشگاه', style: AppText.heading),
            ),
            for (final item in navItems) ...[
              _NavTile(
                icon: item.icon,
                label: item.label,
                selected: _isActive(item.path),
                trailing: item.children.isEmpty
                    ? null
                    : (_collapsed.contains(item.path)
                        ? CupertinoIcons.chevron_down
                        : CupertinoIcons.chevron_up),
                onTap: () {
                  if (item.children.isEmpty) {
                    widget.onSelect(item.path);
                    return;
                  }
                  setState(() {
                    if (!_collapsed.remove(item.path)) {
                      _collapsed.add(item.path);
                    }
                  });
                },
              ),
              if (item.children.isNotEmpty && !_collapsed.contains(item.path))
                for (final child in item.children)
                  Padding(
                    padding:
                        const EdgeInsetsDirectional.only(start: AppSpacing.s4),
                    child: _NavTile(
                      icon: child.icon,
                      label: child.label,
                      selected: _isActive(child.path),
                      onTap: () => widget.onSelect(child.path),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3, vertical: AppSpacing.s2 + 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue1 : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 20,
                color: selected ? AppColors.blue3 : AppColors.neutral3),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Text(
                label,
                style: AppText.body.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.blue4 : AppColors.neutral4,
                ),
              ),
            ),
            if (trailing != null)
              Icon(trailing, size: 14, color: AppColors.neutral3),
          ],
        ),
      ),
    );
  }
}
