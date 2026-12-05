import 'package:openaire_publications/common/network/load_exception.dart';
import 'package:openaire_publications/features/publication/data/data_sources/i_local_publication_data_source.dart';
import 'package:openaire_publications/features/publication/data/data_sources/i_publication_data_source.dart';
import 'package:openaire_publications/features/publication/data/dto/publication_page_dto.dart';
import 'package:openaire_publications/features/publication/data/mappers/publication_mapper.dart';
import 'package:openaire_publications/features/publication/data/mappers/stored_publication_mapper.dart';
import 'package:openaire_publications/features/publication/domain/i_publication_repository.dart';
import 'package:openaire_publications/features/publication/domain/publication_details_model.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';
import 'package:openaire_publications/features/publication/domain/publication_page_model.dart';

final class PublicationRepository implements IPublicationRepository {
  PublicationRepository(this._dataSource, this._local);

  final IPublicationDataSource _dataSource;
  final ILocalPublicationDataSource _local;

  final Map<String, int> _requestTokens = {};
  final Map<String, int> _writtenTokens = {};
  final Map<String, Future<void>> _pageWrites = {};

  static const int _searchLimit = 20;
  static const int _relatedSubjects = 3;
  static const int _relatedPerSubject = 5;

  @override
  Future<PublicationPageModel> getPublications({
    required int page,
    required int pageSize,
  }) => _loadPage(query: '', page: page, pageSize: pageSize);

  @override
  Future<PublicationPageModel> searchPublications(String query) =>
      _loadPage(query: query.trim(), page: 1, pageSize: _searchLimit);

  @override
  Future<PublicationDetailsModel> getDetails(String id) async {
    final publication = (await _dataSource.getPublication(id)).toModel();
    return PublicationDetailsModel(
      publication: publication,
      related: await _loadRelated(publication),
    );
  }

  Future<PublicationPageModel> _loadPage({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    final token = _nextToken(query, page, pageSize);
    try {
      final result = await _dataSource.getPublicationPage(
        page: page,
        pageSize: pageSize,
        title: query.isEmpty ? null : query,
      );
      final items = [for (final dto in result.results) dto.toModel()];
      await _savePage(
        query: query,
        page: page,
        pageSize: pageSize,
        token: token,
        items: items,
      );
      return PublicationPageModel(items: items, fromCache: false);
    } on LoadException catch (error) {
      if (error is! NoConnectionException && error is! TimeoutLoadException) {
        rethrow;
      }
      final cached = await _readPage(
        query: query,
        page: page,
        pageSize: pageSize,
      );
      if (cached == null) rethrow;
      return PublicationPageModel(items: cached, fromCache: true);
    }
  }

  int _nextToken(String query, int page, int pageSize) {
    final key = _tokenKey(query, page, pageSize);
    final token = (_requestTokens[key] ?? 0) + 1;
    _requestTokens[key] = token;
    return token;
  }

  String _tokenKey(String query, int page, int pageSize) =>
      '$query\u0000$page\u0000$pageSize';

  Future<void> _savePage({
    required String query,
    required int page,
    required int pageSize,
    required int token,
    required List<PublicationModel> items,
  }) {
    final key = _tokenKey(query, page, pageSize);
    final previous = _pageWrites[key] ?? Future<void>.value();
    final write = previous.then((_) async {
      if (token <= (_writtenTokens[key] ?? 0)) return;
      try {
        await _local.savePage(
          query: query,
          page: page,
          pageSize: pageSize,
          items: [for (final item in items) item.toStored()],
        );
      } on Object {
        return;
      }
      _writtenTokens[key] = token;
    });
    _pageWrites[key] = write.catchError((Object _) {
      return;
    });
    return _pageWrites[key]!;
  }

  Future<List<PublicationModel>?> _readPage({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    try {
      final cached = await _local.getPage(
        query: query,
        page: page,
        pageSize: pageSize,
      );
      if (cached == null) return null;
      return [for (final dto in cached) dto.toModel()];
    } on Object {
      return null;
    }
  }

  Future<List<PublicationModel>> _loadRelated(
    PublicationModel publication,
  ) async {
    final List<PublicationPageDto> pages;
    try {
      pages = await Future.wait([
        for (final subject in publication.subjects.take(_relatedSubjects))
          _dataSource.getPublicationPage(
            page: 1,
            pageSize: _relatedPerSubject,
            subject: subject,
          ),
      ]);
    } on LoadException {
      return const [];
    }
    final related = <String, PublicationModel>{};
    for (final page in pages) {
      for (final dto in page.results) {
        if (dto.id != publication.id) {
          related.putIfAbsent(dto.id, dto.toModel);
        }
      }
    }
    return related.values.toList();
  }
}
