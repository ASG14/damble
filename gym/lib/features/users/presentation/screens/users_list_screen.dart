import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/navigation/app_top_bar.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/models/staff_profile.dart';
import '../providers/users_feed_controller.dart';
import '../widgets/feed_states.dart';
import '../widgets/job_title_section.dart';
import '../widgets/user_card.dart';
import '../wizards/user_wizard.dart';

/// صفحه‌ی کاربران با سه تب: ورزشکاران (پیش‌فرض)، مربیان و نیروهای خدماتی.
class UsersListScreen extends ConsumerStatefulWidget {
  const UsersListScreen({super.key, required this.kind});

  final PersonKind kind;

  @override
  ConsumerState<UsersListScreen> createState() => _UsersListScreenState();
}

const _tabs = [PersonKind.athlete, PersonKind.coach, PersonKind.staff];

class _UsersListScreenState extends ConsumerState<UsersListScreen> {
  final _scroll = ScrollController();
  Timer? _debounce;

  /// فیلتر عنوان شغلی (فقط برای نیروهای خدماتی)
  String? _jobFilter;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final p = _scroll.position;
    if (p.pixels > p.maxScrollExtent - 300) {
      ref.read(usersFeedProvider(widget.kind).notifier).loadMore();
    }
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(usersFeedProvider(widget.kind).notifier).search(value);
    });
  }

  void _open(String id) => context.push('/users/profile/$id');

  /// نیروهای بارگذاری‌شده بر اساس فیلتر عنوان شغلی
  List<PersonRecord> _visible(List<PersonRecord> all) {
    final filter = _jobFilter;
    if (widget.kind != PersonKind.staff || filter == null) return all;
    return all
        .where((r) => r.profile is StaffProfile &&
            (r.profile as StaffProfile).jobTitle == filter)
        .toList();
  }

  List<Widget> _feedSlivers(UsersFeedState feed, UsersFeedController notifier) {
    if (feed.isLoading && feed.items.isEmpty) {
      return const <Widget>[
        SliverFillRemaining(child: Center(child: CupertinoActivityIndicator())),
      ];
    }
    if (feed.error != null && feed.items.isEmpty) {
      return <Widget>[
        SliverFillRemaining(child: FeedError(onRetry: notifier.refresh)),
      ];
    }
    if (feed.items.isEmpty) {
      return const <Widget>[SliverFillRemaining(child: FeedEmpty())];
    }
    final items = _visible(feed.items);
    if (items.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s6),
              child: Text(
                'در فهرست بارگذاری‌شده، نیرویی با این عنوان شغلی نیست.',
                style: AppText.caption(context),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ];
    }

    final wide = AppShellScope.maybeOf(context)?.isWide ?? false;
    final list = wide
        // دسکتاپ: دو ستون، پر کردن سطری (۱-۲ و ۳-۴ ...)
        ? SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.s2,
              crossAxisSpacing: AppSpacing.s2,
              childAspectRatio: 3.2,
              children: [
                for (final r in items)
                  UserGridCard(record: r, onTap: () => _open(r.user.id.value)),
              ],
            ),
          )
        // موبایل: یک ستون
        : SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              children: [
                for (final r in items)
                  UserCard(record: r, onTap: () => _open(r.user.id.value)),
              ],
            ),
          );

    return <Widget>[
      list,
      SliverToBoxAdapter(child: FeedFooter(isLoadingMore: feed.isLoadingMore)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(usersFeedProvider(widget.kind));
    final notifier = ref.read(usersFeedProvider(widget.kind).notifier);

    return CupertinoPageScaffold(
      navigationBar: appTopBar(context, title: 'کاربران'),
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: notifier.refresh),
          SliverPadding(padding: EdgeInsets.only(top: navBarInset(context))),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: CupertinoSlidingSegmentedControl<PersonKind>(
                groupValue: widget.kind,
                onValueChanged: (k) {
                  if (k != null && k != widget.kind) context.go(k.listRoute);
                },
                children: {
                  for (final k in _tabs)
                    k: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(k.pluralLabel),
                    ),
                },
              ),
            ),
          ),
          // سکشن عناوین شغلی فقط در تب نیروهای خدماتی، بالای فهرست
          if (widget.kind == PersonKind.staff)
            SliverToBoxAdapter(
              child: JobTitleSection(
                selected: _jobFilter,
                allowAll: true,
                onSelected: (v) => setState(() => _jobFilter = v),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: CupertinoSearchTextField(
                placeholder: 'جستجوی نام یا شماره موبایل',
                onChanged: _onSearch,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: AppPrimaryButton(
                label: 'افزودن ${widget.kind.label}',
                icon: CupertinoIcons.add,
                onPressed: () async {
                  final saved = await showWizardSheet<bool>(
                    context,
                    builder: (_) => UserWizard(initialKind: widget.kind),
                  );
                  if (saved == true) notifier.refresh();
                },
              ),
            ),
          ),
          ..._feedSlivers(feed, notifier),
        ],
      ),
    );
  }
}
