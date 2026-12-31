import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/wizard_chrome.dart';
import '../../domain/models/person_kind.dart';
import '../providers/users_feed_controller.dart';
import '../widgets/feed_states.dart';
import '../widgets/user_card.dart';
import '../wizards/user_wizard.dart';

class UsersListScreen extends ConsumerStatefulWidget {
  const UsersListScreen({super.key, required this.kind});

  final PersonKind kind;

  @override
  ConsumerState<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends ConsumerState<UsersListScreen> {
  final _scroll = ScrollController();
  Timer? _debounce;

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

  List<Widget> _body(UsersFeedState feed, UsersFeedController notifier) {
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
    return <Widget>[
      SliverToBoxAdapter(
        child: CupertinoListSection.insetGrouped(
          children: [
            for (final record in feed.items)
              UserCard(
                record: record,
                onTap: () =>
                    context.push('/users/profile/${record.user.id.value}'),
              ),
          ],
        ),
      ),
      SliverToBoxAdapter(child: FeedFooter(isLoadingMore: feed.isLoadingMore)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(usersFeedProvider(widget.kind));
    final notifier = ref.read(usersFeedProvider(widget.kind).notifier);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(widget.kind.pluralLabel),
            leading: appMenuLeading(context),
          ),
          CupertinoSliverRefreshControl(onRefresh: notifier.refresh),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: CupertinoSearchTextField(
                placeholder: 'جستجوی نام یا شماره موبایل',
                onChanged: _onSearch,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
          ..._body(feed, notifier),
        ],
      ),
    );
  }
}
