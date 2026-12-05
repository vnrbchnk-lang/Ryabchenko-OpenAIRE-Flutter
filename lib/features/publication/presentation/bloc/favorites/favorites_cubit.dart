import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openaire_publications/common/platform/export_result.dart';
import 'package:openaire_publications/features/publication/domain/i_favorites_repository.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/favorites/favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository)
    : super(const FavoritesState(items: [], isLoading: true));

  final IFavoritesRepository _repository;

  Future<void> load() async {
    if (state.isSaving) return;
    emit(FavoritesState(items: state.items, isLoading: true));
    try {
      final items = await _repository.getAll();
      if (!isClosed) emit(FavoritesState(items: items));
    } on Object {
      if (!isClosed) {
        emit(FavoritesState(items: state.items, loadFailed: true));
      }
    }
  }

  bool contains(String id) => state.items.any((item) => item.id == id);

  Future<bool> toggle(PublicationModel publication) async {
    if (!state.canChange) return false;
    final next = contains(publication.id)
        ? [
            for (final item in state.items)
              if (item.id != publication.id) item,
          ]
        : [...state.items, publication];
    emit(FavoritesState(items: state.items, isSaving: true));
    try {
      await _repository.saveAll(next);
    } on Object {
      if (!isClosed) emit(FavoritesState(items: state.items));
      return false;
    }
    if (isClosed) return true;
    emit(FavoritesState(items: next));
    return true;
  }

  Future<ExportResult?> export() async {
    if (!state.isReady || state.items.isEmpty) return null;
    return _repository.export(state.items);
  }
}
