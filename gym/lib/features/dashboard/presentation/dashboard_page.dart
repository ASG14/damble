import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/navigation/app_top_bar.dart';
import '../../../core/utils/format.dart';
import 'providers/dashboard_providers.dart';

/// داشبورد در سه سطر: دسترسی سریع، آمار کاربران و حضور، آمار فروش.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(userCountsProvider);
    final attendance = ref.watch(todayAttendanceProvider);
    final today = attendance.valueOrNull;

    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'داشبورد', showBack: false),
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, navBarInset(context) + 8, 16, 32),
        children: [
          // سطر اول: دسترسی سریع
          const _SectionTitle('دسترسی سریع'),
          _Grid(
            wideCount: 4,
            narrowCount: 4,
            children: [
              _ShortcutTile(
                icon: CupertinoIcons.person_2,
                label: 'ورزشکاران',
                onTap: () => context.go('/users/athletes'),
              ),
              _ShortcutTile(
                icon: CupertinoIcons.person_crop_circle,
                label: 'مربیان',
                onTap: () => context.go('/users/coaches'),
              ),
              _ShortcutTile(
                icon: CupertinoIcons.calendar,
                label: 'کلاس‌ها',
                onTap: () => context.go('/classes'),
              ),
              _ShortcutTile(
                icon: CupertinoIcons.settings,
                label: 'تنظیمات',
                onTap: () => context.go('/settings'),
              ),
            ],
          ),

          // سطر دوم: آمار کاربران و حضور
          const SizedBox(height: AppSpacing.s6),
          const _SectionTitle('کاربران و حضور امروز'),
          _Grid(
            wideCount: 5,
            narrowCount: 2,
            children: [
              _StatCard(
                icon: CupertinoIcons.group,
                label: 'کل کاربران',
                value: toPersianDigits(
                    '${counts.athletes + counts.coaches + counts.staff}'),
              ),
              _StatCard(
                icon: CupertinoIcons.person_crop_circle,
                label: 'مربیان',
                value: toPersianDigits('${counts.coaches}'),
              ),
              _StatCard(
                icon: CupertinoIcons.briefcase,
                label: 'نیروهای خدماتی',
                value: toPersianDigits('${counts.staff}'),
              ),
              _StatCard(
                icon: CupertinoIcons.check_mark_circled,
                label: 'ورزشکاران امروز',
                value: attendance.isLoading
                    ? '…'
                    : toPersianDigits('${today?.present ?? 0}'),
              ),
              _StatCard(
                icon: CupertinoIcons.xmark_circle,
                label: 'غایبان امروز',
                value: attendance.isLoading
                    ? '…'
                    : toPersianDigits('${today?.absent ?? 0}'),
              ),
            ],
          ),

          // سطر سوم: فروش (در آینده)
          const SizedBox(height: AppSpacing.s6),
          const _SectionTitle('فروش'),
          _Grid(
            wideCount: 3,
            narrowCount: 2,
            children: const [
              _StatCard(
                icon: CupertinoIcons.money_dollar_circle,
                label: 'فروش امروز',
                value: '—',
                caption: 'به‌زودی',
              ),
              _StatCard(
                icon: CupertinoIcons.chart_bar,
                label: 'فروش این ماه',
                value: '—',
                caption: 'به‌زودی',
              ),
              _StatCard(
                icon: CupertinoIcons.cart,
                label: 'سفارش‌های فعال',
                value: '—',
                caption: 'به‌زودی',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s2, right: 4),
        child: Text(text, style: AppText.heading),
      );
}

/// چیدمان شبکه‌ای؛ با عرض صفحه تعداد ستون‌ها تغییر می‌کند و ردیف‌ها سطری پر می‌شوند.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.children,
    required this.wideCount,
    required this.narrowCount,
  });

  final List<Widget> children;
  final int wideCount;
  final int narrowCount;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final n = wide ? wideCount : narrowCount;
        final width = (constraints.maxWidth - _gap * (n - 1)) / n;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final child in children)
              SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s2),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: c.accent, size: 26),
              const SizedBox(height: AppSpacing.s2),
              Text(
                label,
                style: AppText.caption(context).copyWith(color: c.label),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: c.accent, size: 22),
          const SizedBox(height: AppSpacing.s3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value, style: AppText.title.copyWith(fontSize: 22)),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(label, style: AppText.caption(context)),
          if (caption != null)
            Text(caption!,
                style: AppText.caption(context).copyWith(color: c.warning)),
        ],
      ),
    );
  }
}
