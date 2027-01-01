import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../core/navigation/app_top_bar.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'تنظیمات', showBack: true),
      child: CustomScrollView(
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: navBarInset(context))),
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              children: const [
                CupertinoListTile(
                  leading: Icon(CupertinoIcons.building_2_fill),
                  title: Text('اطلاعات باشگاه'),
                  trailing: CupertinoListTileChevron(),
                ),
                CupertinoListTile(
                  leading: Icon(CupertinoIcons.clock),
                  title: Text('ساعات کاری'),
                  trailing: CupertinoListTileChevron(),
                ),
                CupertinoListTile(
                  leading: Icon(CupertinoIcons.lock_shield),
                  title: Text('نقش‌ها و دسترسی‌ها'),
                  trailing: CupertinoListTileChevron(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
