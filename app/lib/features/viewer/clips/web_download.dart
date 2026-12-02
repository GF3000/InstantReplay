import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Saves [url] (an object URL) as [fileName] through the browser's download.
void downloadUrl(String url, String fileName) {
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(a);
  a.click();
  a.remove();
}

/// Saves [parts], joined, as [fileName]. The Blob takes the parts as they are (no joined copy);
/// its URL is revoked once the browser has had time to start the download.
void downloadParts(List<Uint8List> parts, String fileName, String type) {
  final blob = web.Blob([for (final p in parts) p.toJS].toJS, web.BlobPropertyBag(type: type));
  final url = web.URL.createObjectURL(blob);
  downloadUrl(url, fileName);
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}
