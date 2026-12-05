import 'dart:io';

bool get isBrowserOffline => false;

bool isSocketError(Object? error) => error is SocketException;
