import 'package:flutter/material.dart';
import 'package:openaire_publications/app.dart';
import 'package:openaire_publications/common/settings/settings_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStorage.create();
  runApp(App(settings: settings));
}
