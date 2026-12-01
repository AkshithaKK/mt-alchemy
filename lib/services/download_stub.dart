import 'dart:typed_data';

/// Non-web fallback. The platform is web-first, so these simply report that
/// the action is unavailable.
Future<void> saveFile(Uint8List bytes, String filename, String mimeType) async {
  throw UnsupportedError('File download is only available in the web app.');
}

Future<void> openLink(String url) async {
  throw UnsupportedError('Opening links is only available in the web app.');
}
