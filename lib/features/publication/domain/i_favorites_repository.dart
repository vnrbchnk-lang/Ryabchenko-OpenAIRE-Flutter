import 'package:openaire_publications/common/platform/export_result.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';

abstract interface class IFavoritesRepository {
  Future<List<PublicationModel>> getAll();

  Future<void> saveAll(List<PublicationModel> items);

  Future<ExportResult> export(List<PublicationModel> items);
}
