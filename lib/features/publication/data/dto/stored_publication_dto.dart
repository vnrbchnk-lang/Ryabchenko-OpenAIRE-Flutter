import 'package:json_annotation/json_annotation.dart';

part 'stored_publication_dto.g.dart';

@JsonSerializable(createToJson: true)
class StoredPublicationDto {
  const StoredPublicationDto({
    required this.id,
    required this.mainTitle,
    required this.authors,
    required this.publicationDate,
    required this.description,
    required this.subjects,
    required this.type,
    required this.publisher,
  });

  factory StoredPublicationDto.fromJson(Map<String, dynamic> json) =>
      _$StoredPublicationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredPublicationDtoToJson(this);

  final String id;
  final String mainTitle;
  final List<String> authors;
  final String? publicationDate;
  final String? description;
  final List<String> subjects;
  final String type;
  final String? publisher;
}
