import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../core/design/app_tokens.dart';
import '../../../core/utils/format.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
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
      child: CustomScrollView(
        slivers: [
          const CupertinoSliverNavigationBar(largeTitle: Text('داشبورد')),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.s3,
              crossAxisSpacing: AppSpacing.s3,
              childAspectRatio: 2,
              children: [
                for (final (label, value, icon) in stats)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: AppColors.neutral1,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(icon, color: AppColors.blue3),
                        Text(value, style: AppText.heading),
                        Text(label, style: AppText.caption),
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
