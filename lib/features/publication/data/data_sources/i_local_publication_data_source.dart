import 'package:openaire_publications/features/publication/data/dto/stored_publication_dto.dart';

abstract interface class ILocalPublicationDataSource {
  Future<List<StoredPublicationDto>?> getPage({
    required String query,
    required int page,
    required int pageSize,
  });

  Future<void> savePage({
    required String query,
    required int page,
    required int pageSize,
    required List<StoredPublicationDto> items,
  });

  Future<List<StoredPublicationDto>> getFavorites();

  Future<void> saveFavorites(List<StoredPublicationDto> items);
}
