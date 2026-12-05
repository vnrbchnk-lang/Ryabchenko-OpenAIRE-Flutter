import 'package:openaire_publications/features/publication/data/dto/stored_publication_dto.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';
import 'package:openaire_publications/features/publication/domain/publication_type.dart';

extension PublicationModelStoredMapper on PublicationModel {
  StoredPublicationDto toStored() => StoredPublicationDto(
    id: id,
    mainTitle: mainTitle,
    authors: authors,
    publicationDate: publicationDate,
    description: description,
    subjects: subjects,
    type: type.name,
    publisher: publisher,
  );
}

extension StoredPublicationDtoMapper on StoredPublicationDto {
  PublicationModel toModel() => PublicationModel(
    id: id,
    mainTitle: mainTitle,
    authors: authors,
    publicationDate: publicationDate,
    description: description,
    subjects: subjects,
    type: _typesByName[type] ?? PublicationType.other,
    publisher: publisher,
  );
}

final Map<String, PublicationType> _typesByName = PublicationType.values
    .asNameMap();
