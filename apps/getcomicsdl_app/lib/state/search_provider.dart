import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import 'core_providers.dart';
import 'selection_provider.dart';

enum SearchErrorKind { searchFailed, loadMoreFailed }

class SearchState {
  const SearchState({
    this.query = '',
    this.posts = const [],
    this.page = 0,
    this.totalPages = 0,
    this.totalItems = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorKind,
    this.errorDetail,
  });

  final String query;
  final List<ComicPost> posts;
  final int page;
  final int totalPages;
  final int totalItems;
  final bool isLoading;
  final bool isLoadingMore;
  final SearchErrorKind? errorKind;
  final String? errorDetail;

  bool get hasNextPage => page > 0 && page < totalPages;
  bool get hasError => errorKind != null;

  SearchState copyWith({
    String? query,
    List<ComicPost>? posts,
    int? page,
    int? totalPages,
    int? totalItems,
    bool? isLoading,
    bool? isLoadingMore,
    SearchErrorKind? errorKind,
    String? errorDetail,
    bool clearError = false,
  }) =>
      SearchState(
        query: query ?? this.query,
        posts: posts ?? this.posts,
        page: page ?? this.page,
        totalPages: totalPages ?? this.totalPages,
        totalItems: totalItems ?? this.totalItems,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        errorKind: clearError ? null : (errorKind ?? this.errorKind),
        errorDetail: clearError ? null : (errorDetail ?? this.errorDetail),
      );
}

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchState();

  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return;

    ref.read(selectionProvider.notifier).clear();
    state = state.copyWith(
      query: query,
      isLoading: true,
      clearError: true,
    );

    try {
      final api = ref.read(dataSourceProvider);
      final res = await api.search(query, page: 1, perPage: 20);
      state = SearchState(
        query: query,
        posts: res.posts,
        page: res.page,
        totalPages: res.totalPages,
        totalItems: res.totalItems,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorKind: SearchErrorKind.searchFailed,
        errorDetail: '$e',
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.isLoading || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final api = ref.read(dataSourceProvider);
      final nextPage = state.page + 1;
      final res = await api.search(state.query, page: nextPage, perPage: 20);
      final seenIds = {for (final p in state.posts) p.id};
      final merged = [
        ...state.posts,
        for (final p in res.posts)
          if (seenIds.add(p.id)) p,
      ];
      state = state.copyWith(
        posts: merged,
        page: res.page,
        totalPages: res.totalPages,
        totalItems: res.totalItems,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        errorKind: SearchErrorKind.loadMoreFailed,
        errorDetail: '$e',
      );
    }
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);
