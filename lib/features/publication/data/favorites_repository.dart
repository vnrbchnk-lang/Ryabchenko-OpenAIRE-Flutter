import 'dart:convert';

import 'package:openaire_publications/common/platform/file_export.dart';
import 'package:openaire_publications/features/publication/data/data_sources/i_local_publication_data_source.dart';
import 'package:openaire_publications/features/publication/data/mappers/stored_publication_mapper.dart';
import 'package:openaire_publications/features/publication/domain/i_favorites_repository.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';

final class FavoritesRepository implements IFavoritesRepository {
  const FavoritesRepository(this._local);

  final ILocalPublicationDataSource _local;

  static const String _fileName = 'openaire_favorites.json';

  @override
  Future<List<PublicationModel>> getAll() async => [
    for (final item in await _local.getFavorites()) item.toModel(),
  ];

  @override
  Future<void> saveAll(List<PublicationModel> items) =>
      _local.saveFavorites([for (final item in items) item.toStored()]);

  @override
  Future<ExportResult> export(List<PublicationModel> items) {
    final data = [for (final item in items) item.toStored().toJson()];
    final content = const JsonEncoder.withIndent('  ').convert(data);
    return exportTextFile(_fileName, '$content\n');
  }
}
