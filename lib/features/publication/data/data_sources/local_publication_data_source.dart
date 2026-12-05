import 'dart:convert';

import 'package:openaire_publications/features/publication/data/data_sources/i_local_publication_data_source.dart';
import 'package:openaire_publications/features/publication/data/dto/stored_publication_dto.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class LocalPublicationDataSource implements ILocalPublicationDataSource {
  LocalPublicationDataSource(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const String _favoritesKey = 'favorites';

  static String _pageKey(String query, int page, int pageSize) => query.isEmpty
      ? 'page_${page}_$pageSize'
      : 'search_${Uri.encodeComponent(query)}_${page}_$pageSize';

  @override
  Future<List<StoredPublicationDto>?> getPage({
    required String query,
    required int page,
    required int pageSize,
  }) => _readList(_pageKey(query, page, pageSize));

  @override
  Future<void> savePage({
    required String query,
    required int page,
    required int pageSize,
    required List<StoredPublicationDto> items,
  }) => _writeList(_pageKey(query, page, pageSize), items);

  @override
  Future<List<StoredPublicationDto>> getFavorites() async =>
      await _readList(_favoritesKey) ?? [];

  @override
  Future<void> saveFavorites(List<StoredPublicationDto> items) =>
      _writeList(_favoritesKey, items);

  Future<List<StoredPublicationDto>?> _readList(String key) async {
    final json = await _prefs.getString(key);
    if (json == null) return null;
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return [
        for (final item in list)
          StoredPublicationDto.fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      return null;
    }
  }

  Future<void> _writeList(String key, List<StoredPublicationDto> items) =>
      _prefs.setString(
        key,
        jsonEncode([for (final item in items) item.toJson()]),
      );
}
