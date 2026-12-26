import 'dart:io';

import 'package:flutter/services.dart';

/// Gives the two 3D games their files from inside the app: a small server that only this phone can reach.
/// They are pages with modules, and those do not open from plain files.
class GameFiles {
  HttpServer? _server;

  /// The usual door is always the same, so that a game finds its own saved levels again.
  static const _port = 47613;

  Future<Uri> open(String page, Map<String, String> query) async {
    var s = _server;
    if (s == null) {
      try {
        s = await HttpServer.bind(InternetAddress.loopbackIPv4, _port);
      } on SocketException {
        s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      }
      _server = s;
      s.listen(_answer, onError: (_) {});
    }
    return Uri(scheme: 'http', host: '127.0.0.1', port: s.port, path: '/$page', queryParameters: query);
  }

  Future<void> close() async {
    final s = _server;
    _server = null;
    await s?.close(force: true);
  }

  static String? typeOf(String path) => const {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript; charset=utf-8',
    'json': 'application/json',
    'webp': 'image/webp',
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'mp3': 'audio/mpeg',
    'bin': 'application/octet-stream',
  }[path.split('.').last];

  Future<void> _answer(HttpRequest q) async {
    final path = q.uri.path, type = typeOf(path), a = q.response;
    try {
      if (q.method != 'GET' || type == null || path.contains('..') || !(path.startsWith('/funk/') || path.startsWith('/river/'))) {
        a.statusCode = HttpStatus.notFound;
      } else {
        final d = await rootBundle.load('assets/web$path');
        a.headers
          ..set(HttpHeaders.contentTypeHeader, type)
          ..set(HttpHeaders.cacheControlHeader, 'no-cache')
          ..contentLength = d.lengthInBytes;
        a.add(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
      }
    } catch (_) {
      a.statusCode = HttpStatus.notFound;
    }
    try {
      await a.close();
    } catch (_) {
      // the game was closed while it was loading
    }
  }
}
