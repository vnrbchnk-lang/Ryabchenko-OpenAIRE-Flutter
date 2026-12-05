import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:openaire_publications/common/settings/settings_storage.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._settings) : super(_settings.locale);

  final SettingsStorage _settings;

  void toggle() {
    final next = state.languageCode == 'ru'
        ? const Locale('en')
        : const Locale('ru');
    emit(next);
    _settings.setLocale(next);
  }
}
