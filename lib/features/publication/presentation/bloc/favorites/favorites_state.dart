import 'package:openaire_publications/features/publication/domain/publication_model.dart';

final class FavoritesState {
  const FavoritesState({
    required this.items,
    this.isLoading = false,
    this.loadFailed = false,
    this.isSaving = false,
  });

  final List<PublicationModel> items;
  final bool isLoading;
  final bool loadFailed;
  final bool isSaving;

  bool get isReady => !isLoading && !loadFailed;

  bool get canChange => isReady && !isSaving;
}
