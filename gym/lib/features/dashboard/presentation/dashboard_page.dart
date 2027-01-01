import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/navigation/app_top_bar.dart';
import '../../../core/utils/format.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final stats = [
      ('اعضای فعال', toPersianDigits('128'), CupertinoIcons.person_2_fill),
      ('کلاس‌های امروز', toPersianDigits('6'), CupertinoIcons.calendar),
      ('ورود امروز', toPersianDigits('41'), CupertinoIcons.checkmark_seal_fill),
      (
        'درآمد این ماه',
        formatToman(184000000),
        CupertinoIcons.money_dollar_circle_fill
      ),
    ];

    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'داشبورد', showBack: false),
      child: CustomScrollView(
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: navBarInset(context))),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.s3,
              crossAxisSpacing: AppSpacing.s3,
              childAspectRatio: 1.45,
              children: [
                for (final (label, value, icon) in stats)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(icon, color: c.accent, size: 24),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(value, style: AppText.heading),
                        ),
                        Text(label, style: AppText.caption(context)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
