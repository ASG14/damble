import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design/app_tokens.dart';
import '../../domain/models/person_kind.dart';
import '../providers/users_feed_controller.dart';
import '../widgets/feed_states.dart';
import '../widgets/user_card.dart';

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
      SliverList.builder(
        itemCount: feed.items.length,
        itemBuilder: (context, i) {
          final record = feed.items[i];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s1,
            ),
            child: UserCard(
              record: record,
              onTap: () =>
                  context.push('/users/profile/${record.user.id.value}'),
            ),
          );
        },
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
            trailing: CupertinoButton(
              color: AppColors.blue3,
              borderRadius: BorderRadius.circular(10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onPressed: () => context.push('/users/new/${widget.kind.code}'),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(CupertinoIcons.add, size: 16),
                const SizedBox(width: 5),
                Text('افزودن ${widget.kind.label}')
              ]),
            ),
          ),
          CupertinoSliverRefreshControl(onRefresh: notifier.refresh),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s2,
                AppSpacing.s4,
                AppSpacing.s2,
              ),
              child: CupertinoSearchTextField(
                placeholder: 'جستجوی نام یا شماره موبایل',
                onChanged: _onSearch,
              ),
            ),
          ),
          ..._body(feed, notifier),
        ],
      ),
    );
  }
}
