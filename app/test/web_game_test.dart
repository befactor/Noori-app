import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/web_game.dart';

void main() {
  test('the 3D games get all their files from the app, and nothing else is given out', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    final f = GameFiles(), web = HttpClient();
    Future<(int, String?, int)> get(Uri u) async {
      final a = await (await web.getUrl(u)).close();
      return (a.statusCode, a.headers.contentType?.mimeType, (await a.expand((x) => x).toList()).length);
    }

    final home = await f.open('funk/index.html', {'l': 'ar', 'p': 'سالم'});
    expect(home.host, '127.0.0.1');
    final page = await get(home);
    expect((page.$1, page.$2, page.$3), (200, 'text/html', File('assets/web/funk/index.html').lengthSync()));
    for (final d in ['funk', 'river']) {
      for (final x in Directory('assets/web/$d').listSync(recursive: true).whereType<File>()) {
        final path = x.path.substring('assets/web/'.length), a = await get(home.replace(path: '/$path'));
        expect((a.$1, a.$3), (200, x.lengthSync()), reason: path);
        expect(GameFiles.typeOf(path), isNotNull, reason: path);
      }
    }
    for (final no in ['/teacher.mp3', '/', '/funk/none.js', '/img/mascot.webp']) {
      expect((await get(home.replace(path: no))).$1, 404, reason: no);
    }
    await f.close();
    web.close(force: true);
  });
}
