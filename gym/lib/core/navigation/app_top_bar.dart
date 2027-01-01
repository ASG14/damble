import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import '../design/app_tokens.dart';
import 'app_shell.dart';

/// نوار بالای همه‌ی صفحات.
/// موبایل: دکمه‌ی همبرگری و عنوان در سمت راست، دکمه‌ی بازگشت در سمت چپ.
/// دسکتاپ: عنوان وسط نوار و دکمه‌ی بازگشت در سمت چپ.
/// [showBack] را برای داشبورد false بگذارید.
CupertinoNavigationBar appTopBar(
  BuildContext context, {
  required String title,
  Widget? action,
  bool showBack = true,
}) {
  final scope = AppShellScope.maybeOf(context);
  final narrow = scope != null && !scope.isWide;

  final trailingChildren = <Widget>[
    if (action != null) action,
    if (action != null && showBack) const SizedBox(width: AppSpacing.s3),
    if (showBack) const _BackButton(),
  ];

  return CupertinoNavigationBar(
    automaticallyImplyLeading: false,
    leading: narrow
        ? ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: scope.openSidebar,
                  child: const Icon(CupertinoIcons.line_horizontal_3),
                ),
                const SizedBox(width: AppSpacing.s2),
                Flexible(
                  child: Text(
                    title,
                    style: AppText.heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
        : null,
    middle: narrow
        ? null
        : Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: trailingChildren.isEmpty
        ? null
        : Row(mainAxisSize: MainAxisSize.min, children: trailingChildren),
  );
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/dashboard');
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            rtl ? CupertinoIcons.chevron_forward : CupertinoIcons.chevron_back,
            size: 18,
          ),
          const SizedBox(width: 2),
          const Text('بازگشت'),
        ],
      ),
    );
  }
}

/// ارتفاع نوار بالا همراه با نوار وضعیت.
/// CupertinoPageScaffold فقط برای ListView های primary فاصله را خودکار می‌دهد.
/// برای CustomScrollView ها این فاصله را با SliverPadding و این مقدار بدهید،
/// وگرنه محتوا زیر نوار بالا پنهان می‌شود.
double navBarInset(BuildContext context) =>
    44 + MediaQuery.paddingOf(context).top;
