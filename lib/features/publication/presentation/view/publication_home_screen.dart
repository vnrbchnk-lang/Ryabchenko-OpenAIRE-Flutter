import 'package:flutter/material.dart';
import 'package:openaire_publications/l10n/app_localizations.dart';

class PublicationHomeScreen extends StatelessWidget {
  const PublicationHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          AppLocalizations.of(context).selectPublicationHint,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
