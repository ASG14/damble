import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import '../design/app_tokens.dart';
import 'app_sidebar.dart';

/// وضعیت پوسته‌ی اپ برای صفحات فرزند: عریض بودن صفحه و باز کردن منو.
class AppShellScope extends InheritedWidget {
  const AppShellScope({
    super.key,
    required this.isWide,
    required this.openSidebar,
    required super.child,
  });

  final bool isWide;
  final VoidCallback openSidebar;

  static AppShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellScope>();

  @override
  bool updateShouldNotify(AppShellScope oldWidget) =>
      isWide != oldWidget.isWide;
}

/// دسکتاپ: سایدبار ثابت سمت راست. موبایل: منوی کشویی از سمت راست با دکمه‌ی همبرگری در نوار بالا.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _wideBreakpoint = 720.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;
        final content = AppShellScope(
          isWide: wide,
          openSidebar: () => _openDrawer(context),
          child: child,
        );
        if (!wide) return content;
        return Row(
          children: [
            SizedBox(
              width: 260,
              child: AppSidebar(location: location, onSelect: context.go),
            ),
            ColoredBox(
              color: AppColors.of(context).separator,
              child: const SizedBox(width: 1),
            ),
            Expanded(child: content),
          ],
        );
      },
    );
  }

  void _openDrawer(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'بستن منو',
      barrierColor: const Color(0x66000000),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, _, __) => Align(
        // در RTL این سمت راست صفحه است.
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(
          width: 280,
          height: double.infinity,
          child: AppSidebar(
            location: location,
            onSelect: (path) {
              Navigator.of(dialogContext).pop();
              dialogContext.go(path);
            },
          ),
        ),
      ),
      transitionBuilder: (ctx, animation, _, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      ),
    );
  }
}
