import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openaire_publications/common/network/load_exception.dart';
import 'package:openaire_publications/features/publication/domain/i_publication_repository.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/list/publication_list_state.dart';

class PublicationListCubit extends Cubit<PublicationListState> {
  PublicationListCubit(this._repository)
    : super(const PublicationListLoading(query: ''));

  final IPublicationRepository _repository;

  static const int _pageSize = 20;

  static const Duration _searchDelay = Duration(milliseconds: 400);

  Timer? _searchTimer;

  String? _pendingQuery;

  int _generation = 0;

  Future<void> load() => _load('');

  Future<void> retry() => _load(_pendingQuery ?? state.query);

  void search(String query) {
    _generation++;
    _searchTimer?.cancel();
    final normalized = query.trim();
    _pendingQuery = normalized;
    _searchTimer = Timer(_searchDelay, () => _load(normalized));
  }

  Future<void> loadMore() async {
    if (_pendingQuery != null) return;
    final current = state;
    if (current is! PublicationListLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    await _loadMore(current, current.page + 1);
  }

  Future<void> retryLoadMore() async {
    if (_pendingQuery != null) return;
    final current = state;
    if (current is! PublicationListLoaded || current.loadMoreError == null) {
      return;
    }
    await _loadMore(current, current.page + 1);
  }

  Future<void> _loadMore(PublicationListLoaded current, int page) async {
    final generation = _generation;
    emit(
      PublicationListLoaded(
        query: current.query,
        items: current.items,
        page: current.page,
        hasMore: true,
        isLoadingMore: true,
        fromCache: current.fromCache,
      ),
    );
    try {
      final next = await _repository.getPublications(
        page: page,
        pageSize: _pageSize,
      );
      if (isClosed ||
          generation != _generation ||
          state.query != current.query) {
        return;
      }
      emit(
        PublicationListLoaded(
          query: current.query,
          items: [...current.items, ...next.items],
          page: page,
          hasMore: next.items.length == _pageSize,
          fromCache: current.fromCache || next.fromCache,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed ||
          generation != _generation ||
          state.query != current.query) {
        return;
      }
      emit(
        PublicationListLoaded(
          query: current.query,
          items: current.items,
          page: current.page,
          hasMore: true,
          loadMoreError: error,
          fromCache: current.fromCache,
        ),
      );
    }
  }

  Future<void> _load(String query) async {
    _searchTimer?.cancel();
    _pendingQuery = null;
    final generation = ++_generation;
    emit(PublicationListLoading(query: query));
    try {
      final page = query.isEmpty
          ? await _repository.getPublications(page: 1, pageSize: _pageSize)
          : await _repository.searchPublications(query);
      if (isClosed || generation != _generation || state.query != query) return;
      emit(
        PublicationListLoaded(
          query: query,
          items: page.items,
          page: 1,
          hasMore: query.isEmpty && page.items.length == _pageSize,
          fromCache: page.fromCache,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed || generation != _generation || state.query != query) return;
      emit(PublicationListFailure(query: query, error: error));
    }
  }

  @override
  Future<void> close() {
    _searchTimer?.cancel();
    return super.close();
  }
}
