import 'package:web/web.dart' as web;

bool get isBrowserOffline => !web.window.navigator.onLine;

bool isSocketError(Object? error) => false;
