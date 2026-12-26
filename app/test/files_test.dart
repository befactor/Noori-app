import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rabee/core/sound.dart';

import 'helpers.dart';

void main() {
  final r = readContent().reciters.first;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('rabee'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('an ayah is downloaded once, then read from the device', () async {
    final asked = <String>[];
    final f = ReciterFiles(
      folder: () async => dir,
      client: MockClient((q) async {
        asked.add(q.url.path);
        return http.Response.bytes(List.filled(5000, 7), 200);
      }),
    );
    final both = await Future.wait([f.get(r, 112, 1), f.get(r, 112, 1)]).timeout(const Duration(seconds: 5));
    expect(both.first.lengthSync(), 5000);
    await f.get(r, 112, 1);
    expect(asked, ['/data/${r.folder}/112001.mp3']);
  });

  test('no internet, a missing file or a broken answer: a clear refusal, and nothing half-saved', () async {
    for (final c in [
      MockClient((_) async => throw const SocketException('off')),
      MockClient((_) async => http.Response('no', 404)),
      MockClient((_) async => http.Response('<html>', 200)),
    ]) {
      await expectLater(ReciterFiles(folder: () async => dir, client: c).get(r, 1, 7).timeout(const Duration(seconds: 5)), throwsA(isA<AudioUnavailable>()));
    }
    expect(dir.listSync(recursive: true).whereType<File>(), isEmpty);
  });
}
