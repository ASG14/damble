import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../core/design/app_tokens.dart';

class FeedEmpty extends StatelessWidget {
  const FeedEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.person_2,
                size: 48, color: AppColors.of(context).tertiaryLabel),
            const SizedBox(height: AppSpacing.s3),
            const Text('موردی یافت نشد', style: AppText.heading),
            const SizedBox(height: AppSpacing.s1),
            Text(
              'با دکمه‌ی افزودن بالای صفحه می‌توانید کاربر جدید اضافه کنید.',
              style: AppText.caption(context),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class FeedError extends StatelessWidget {
  const FeedError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('خطا در بارگذاری اطلاعات', style: AppText.heading),
          CupertinoButton(onPressed: onRetry, child: const Text('تلاش مجدد')),
        ],
      ),
    );
  }
}

class FeedFooter extends StatelessWidget {
  const FeedFooter({super.key, required this.isLoadingMore});

  final bool isLoadingMore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Center(
        child: isLoadingMore
            ? const CupertinoActivityIndicator()
            : const SizedBox.shrink(),
      ),
    );
  }
}
