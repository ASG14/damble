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

/// دکمه‌ی منو برای نوار بالای صفحات اصلی در موبایل.
/// در نمایش عریض (سایدبار ثابت) null برمی‌گرداند تا دکمه‌ای نمایش داده نشود.
Widget? appMenuLeading(BuildContext context) {
  final scope = AppShellScope.maybeOf(context);
  if (scope == null || scope.isWide) return null;
  return CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: scope.openSidebar,
    child: const Icon(CupertinoIcons.sidebar_left),
  );
}

/// در صفحه‌ی عریض، نوار کناری ثابت است. در موبایل با دکمه‌ی نوار بالای صفحه باز می‌شود.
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
          openSidebar: () => _openSidebar(context),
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

  void _openSidebar(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoPopupSurface(
        child: SizedBox(
          height: MediaQuery.sizeOf(popupContext).height * 0.7,
          child: AppSidebar(
            location: location,
            onSelect: (path) {
              popupContext.go(path);
              Navigator.of(popupContext).pop();
            },
          ),
        ),
      ),
    );
  }
}
