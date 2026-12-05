import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openaire_publications/common/locale/locale_cubit.dart';
import 'package:openaire_publications/common/navigation/app_router.dart';
import 'package:openaire_publications/common/network/dio_client.dart';
import 'package:openaire_publications/common/settings/settings_storage.dart';
import 'package:openaire_publications/common/theme/app_theme.dart';
import 'package:openaire_publications/common/theme/theme_cubit.dart';
import 'package:openaire_publications/features/publication/data/api/publication_api.dart';
import 'package:openaire_publications/features/publication/data/data_sources/local_publication_data_source.dart';
import 'package:openaire_publications/features/publication/data/data_sources/network_publication_data_source.dart';
import 'package:openaire_publications/features/publication/data/favorites_repository.dart';
import 'package:openaire_publications/features/publication/data/publication_repository.dart';
import 'package:openaire_publications/features/publication/domain/i_favorites_repository.dart';
import 'package:openaire_publications/features/publication/domain/i_publication_repository.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:openaire_publications/features/publication/presentation/bloc/list/publication_list_cubit.dart';
import 'package:openaire_publications/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class App extends StatelessWidget {
  const App({super.key, required this.settings});

  final SettingsStorage settings;

  @override
  Widget build(BuildContext context) {
    final local = LocalPublicationDataSource(SharedPreferencesAsync());
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IPublicationRepository>(
          create: (_) => PublicationRepository(
            NetworkPublicationDataSource(PublicationApi(DioClient.create())),
            local,
          ),
        ),
        RepositoryProvider<IFavoritesRepository>(
          create: (_) => FavoritesRepository(local),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                PublicationListCubit(context.read<IPublicationRepository>())
                  ..load(),
          ),
          BlocProvider(
            create: (context) =>
                FavoritesCubit(context.read<IFavoritesRepository>())..load(),
          ),
          BlocProvider(create: (_) => ThemeCubit(settings)),
          BlocProvider(create: (_) => LocaleCubit(settings)),
        ],
        child: Builder(
          builder: (context) {
            final themeMode = context.watch<ThemeCubit>().state;
            final locale = context.watch<LocaleCubit>().state;
            return MaterialApp.router(
              routerConfig: AppRouter.router,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
  }
}
