import 'package:openaire_publications/features/publication/domain/publication_model.dart';

final class PublicationPageModel {
  const PublicationPageModel({required this.items, required this.fromCache});

  final List<PublicationModel> items;
  final bool fromCache;
}
