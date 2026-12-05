// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_publication_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredPublicationDto _$StoredPublicationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StoredPublicationDto', json, ($checkedConvert) {
  final val = StoredPublicationDto(
    id: $checkedConvert('id', (v) => v as String),
    mainTitle: $checkedConvert('mainTitle', (v) => v as String),
    authors: $checkedConvert(
      'authors',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    publicationDate: $checkedConvert('publicationDate', (v) => v as String?),
    description: $checkedConvert('description', (v) => v as String?),
    subjects: $checkedConvert(
      'subjects',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    type: $checkedConvert('type', (v) => v as String),
    publisher: $checkedConvert('publisher', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$StoredPublicationDtoToJson(
  StoredPublicationDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'mainTitle': instance.mainTitle,
  'authors': instance.authors,
  'publicationDate': instance.publicationDate,
  'description': instance.description,
  'subjects': instance.subjects,
  'type': instance.type,
  'publisher': instance.publisher,
};
