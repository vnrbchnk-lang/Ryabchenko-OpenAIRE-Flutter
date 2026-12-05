import 'dart:io';

import 'package:flutter/services.dart';
import 'package:openaire_publications/common/platform/export_result.dart';
import 'package:path_provider/path_provider.dart';

Future<ExportResult> exportTextFile(String fileName, String content) async {
  final Directory directory;
  try {
    directory = await _exportDirectory();
  } on MissingPluginException {
    return const NotSupported();
  } on UnsupportedError {
    return const NotSupported();
  } on MissingPlatformDirectoryException catch (error) {
    return ExportFailed(error.message);
  } on FileSystemException catch (error) {
    return ExportFailed(error.message);
  } on Object catch (error) {
    return ExportFailed(error.toString());
  }
  try {
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(content);
    return SavedTo(file.path);
  } on FileSystemException catch (error) {
    return ExportFailed(error.message);
  }
}

Future<Directory> _exportDirectory() async {
  try {
    final downloads = await getDownloadsDirectory();
    if (downloads != null && downloads.existsSync()) return downloads;
  } on MissingPluginException {
    return getApplicationDocumentsDirectory();
  } on UnsupportedError {
    return getApplicationDocumentsDirectory();
  } on MissingPlatformDirectoryException {
    return getApplicationDocumentsDirectory();
  } on FileSystemException {
    return getApplicationDocumentsDirectory();
  }
  return getApplicationDocumentsDirectory();
}
