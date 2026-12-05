import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:openaire_publications/common/layout/adaptive_shell.dart';
import 'package:openaire_publications/common/widgets/app_scaffold.dart';
import 'package:openaire_publications/features/publication/presentation/view/favorites_screen.dart';
import 'package:openaire_publications/features/publication/presentation/view/publication_detail_screen.dart';
import 'package:openaire_publications/features/publication/presentation/view/publication_home_screen.dart';
import 'package:openaire_publications/l10n/app_localizations.dart';

abstract final class AppRoutes {
  static const String list = '/';
  static const String favorites = '/favorites';
  static String detail(String id) => '/publication/$id';
}

abstract final class AppRouter {
  static final GoRouter router = _create();

  static GoRouter _create() {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    return GoRouter(
      initialLocation: AppRoutes.list,
      routes: [
        ShellRoute(
          builder: (context, state, child) => AdaptiveShell(
            isRoot: state.uri.path == AppRoutes.list,
            child: child,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.list,
              builder: (context, state) => const PublicationHomeScreen(),
              routes: [
                GoRoute(
                  path: 'favorites',
                  builder: (context, state) => const FavoritesScreen(),
                ),
                GoRoute(
                  path: 'publication/:id',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return PublicationDetailScreen(key: ValueKey(id), id: id);
                  },
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => const _NotFoundScreen(),
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(child: Text(AppLocalizations.of(context).pageNotFound)),
    );
  }
}
