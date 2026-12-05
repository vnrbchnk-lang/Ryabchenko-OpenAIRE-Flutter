import 'package:openaire_publications/features/publication/domain/publication_details_model.dart';
import 'package:openaire_publications/features/publication/domain/publication_page_model.dart';

abstract interface class IPublicationRepository {
  Future<PublicationPageModel> getPublications({
    required int page,
    required int pageSize,
  });

  Future<PublicationDetailsModel> getDetails(String id);

  Future<PublicationPageModel> searchPublications(String query);
}
