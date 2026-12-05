import 'package:openaire_publications/common/network/load_exception.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';

sealed class PublicationListState {
  const PublicationListState({required this.query});

  final String query;
}

final class PublicationListLoading extends PublicationListState {
  const PublicationListLoading({required super.query});
}

final class PublicationListLoaded extends PublicationListState {
  const PublicationListLoaded({
    required super.query,
    required this.items,
    required this.page,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.fromCache = false,
  });

  final List<PublicationModel> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final LoadException? loadMoreError;
  final bool fromCache;
}

final class PublicationListFailure extends PublicationListState {
  const PublicationListFailure({required super.query, required this.error});

  final LoadException error;
}
