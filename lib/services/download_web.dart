import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Triggers a browser download of [bytes] as [filename].
Future<void> saveFile(Uint8List bytes, String filename, String mimeType) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType));
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

/// Opens [url] in the browser. mailto: links are opened in place, which hands
/// them to the mail app without a popup that Safari might block.
Future<void> openLink(String url) async {
  if (url.startsWith('mailto:')) {
    web.window.location.href = url;
  } else {
    web.window.open(url, '_blank');
  }
}
