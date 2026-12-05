import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openaire_publications/features/publication/domain/publication_model.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:openaire_publications/l10n/app_localizations.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.publication});

  final PublicationModel publication;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<FavoritesCubit>().state;
    final selected = state.items.any((item) => item.id == publication.id);
    return IconButton(
      onPressed: state.canChange ? () => _toggle(context) : null,
      tooltip: selected ? l10n.actionRemoveFavorite : l10n.actionAddFavorite,
      icon: Icon(selected ? Icons.star : Icons.star_border),
    );
  }

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).favoritesSaveFailed;
    final succeeded = await context.read<FavoritesCubit>().toggle(publication);
    if (!succeeded) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
