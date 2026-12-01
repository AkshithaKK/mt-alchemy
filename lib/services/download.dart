/// Browser helpers: save a generated file and open a link (e.g. mailto:).
/// The web version uses package:web; other platforms get a stub so the
/// rest of the app and the unit tests still compile.
library;

export 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
