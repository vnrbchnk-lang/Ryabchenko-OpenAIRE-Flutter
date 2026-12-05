import 'dart:js_interop';

import 'package:openaire_publications/common/platform/export_result.dart';
import 'package:web/web.dart' as web;

Future<ExportResult> exportTextFile(String fileName, String content) async {
  web.HTMLAnchorElement? anchor;
  String? url;
  try {
    final blob = web.Blob(
      [content.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    url = web.URL.createObjectURL(blob);
    anchor = web.HTMLAnchorElement();
    anchor.href = url;
    anchor.download = fileName;
    web.document.body?.append(anchor);
    anchor.click();
    return const Downloaded();
  } on Object catch (error) {
    return ExportFailed(error.toString());
  } finally {
    _removeAnchor(anchor);
    final revokeUrl = url;
    if (revokeUrl != null) {
      Future<void>.delayed(const Duration(seconds: 1), () {
        try {
          web.URL.revokeObjectURL(revokeUrl);
        } on Object {
          return;
        }
      });
    }
  }
}

void _removeAnchor(web.HTMLAnchorElement? anchor) {
  try {
    anchor?.remove();
  } on Object {
    return;
  }
}
