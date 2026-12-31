import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import '../design/app_tokens.dart';
import 'app_sidebar.dart';

/// در صفحه‌ی عریض، نوار کناری ثابت است. در موبایل با دکمه باز می‌شود.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _wideBreakpoint = 720.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _wideBreakpoint) {
          return Row(
            children: [
              SizedBox(
                width: 260,
                child: AppSidebar(location: location, onSelect: context.go),
              ),
              ColoredBox(
                  color: AppColors.of(context).separator,
                  child: const SizedBox(width: 1)),
              Expanded(child: child),
            ],
          );
        }
        return Stack(
          children: [
            child,
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + AppSpacing.s2,
              start: AppSpacing.s2,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _openSidebar(context),
                child: const Icon(CupertinoIcons.sidebar_left),
              ),
            ),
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
          height: MediaQuery.sizeOf(context).height * 0.7,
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
