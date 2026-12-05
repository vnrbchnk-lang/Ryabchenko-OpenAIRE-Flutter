import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openaire_publications/common/platform/export_result.dart';
import 'package:openaire_publications/common/widgets/app_scaffold.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/favorites/favorites_state.dart';
import 'package:openaire_publications/features/publication/presentation/view/widgets/favorite_button.dart';
import 'package:openaire_publications/features/publication/presentation/view/widgets/publication_card.dart';
import 'package:openaire_publications/l10n/app_localizations.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FavoritesCubit>();
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) => AppScaffold(
        actions: [
          IconButton(
            onPressed:
                state.isReady && state.items.isNotEmpty && !state.isSaving
                ? () => _export(context)
                : null,
            tooltip: l10n.actionExportFavorites,
            icon: const Icon(Icons.file_download),
          ),
        ],
        body: _body(state, l10n, cubit),
      ),
    );
  }

  Widget _body(
    FavoritesState state,
    AppLocalizations l10n,
    FavoritesCubit cubit,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(l10n.favoritesLoadFailed, textAlign: TextAlign.center),
              FilledButton.tonal(
                onPressed: cubit.load,
                child: Text(l10n.actionRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (state.items.isEmpty) {
      return Center(child: Text(l10n.favoritesEmpty));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final publication = state.items[index];
        return PublicationCard(
          publication: publication,
          trailing: FavoriteButton(publication: publication),
        );
      },
    );
  }

  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await context.read<FavoritesCubit>().export();
    if (result == null) return;
    final message = switch (result) {
      SavedTo(:final path) => l10n.exportSavedTo(path),
      Downloaded() => l10n.exportDownloaded,
      NotSupported() => l10n.exportNotSupported,
      ExportFailed(:final reason) => l10n.exportFailed(reason),
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
