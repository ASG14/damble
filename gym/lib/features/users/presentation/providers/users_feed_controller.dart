import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/session/session.dart';
import '../../domain/models/person_kind.dart';
import '../../domain/models/person_record.dart';
import '../../domain/repositories/users_repository.dart';
import 'users_providers.dart';

final class UsersFeedState {
  const UsersFeedState({
    this.items = const [],
    this.query = '',
    this.nextCursor,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final List<PersonRecord> items;
  final String query;
  final int? nextCursor;
  final bool isLoading;
  final bool isLoadingMore;
  final Object? error;

  bool get hasMore => nextCursor != null;
}

/// فید هر نوع کاربر (کارکنان، مربیان، ورزشکاران) با صفحه‌بندی و جستجو
final usersFeedProvider =
    NotifierProvider.family<UsersFeedController, UsersFeedState, PersonKind>(
  UsersFeedController.new,
);

class UsersFeedController extends FamilyNotifier<UsersFeedState, PersonKind> {
  @override
  UsersFeedState build(PersonKind arg) {
    Future.microtask(refresh);
    return const UsersFeedState(isLoading: true);
  }

  Future<UsersPage> _fetch({int? cursor}) {
    return ref.read(usersRepositoryProvider).fetchPage(
          gymId: ref.read(currentGymIdProvider),
          kind: arg,
          query: state.query,
          cursor: cursor,
        );
  }

  Future<void> refresh() async {
    state =
        UsersFeedState(items: state.items, query: state.query, isLoading: true);
    try {
      final page = await _fetch();
      state = UsersFeedState(
        items: page.items,
        query: state.query,
        nextCursor: page.nextCursor,
      );
    } catch (e) {
      state = UsersFeedState(items: state.items, query: state.query, error: e);
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;
    state = UsersFeedState(
      items: state.items,
      query: state.query,
      nextCursor: state.nextCursor,
      isLoadingMore: true,
    );
    try {
      final page = await _fetch(cursor: state.nextCursor);
      state = UsersFeedState(
        items: [...state.items, ...page.items],
        query: state.query,
        nextCursor: page.nextCursor,
      );
    } catch (e) {
      state = UsersFeedState(
        items: state.items,
        query: state.query,
        nextCursor: state.nextCursor,
        error: e,
      );
    }
  }

  Future<void> search(String query) async {
    state = UsersFeedState(query: query);
    await refresh();
  }
}
