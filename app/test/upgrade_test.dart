import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/store.dart';

import 'helpers.dart';

/// saved_1_0.json was written by the store of version 1.0 (2 on iPhone, 3 on Android): two children, a surah half
/// memorized, the reciter that has been taken out since, stickers put in the first book, the parents' code.
void main() {
  final was = (jsonDecode(File('test/saved_1_0.json').readAsStringSync()) as Map).cast<String, String>();

  void same(dynamic a, dynamic b, String at) {
    if (a is Map) {
      for (final k in a.keys) {
        expect(b, isA<Map<dynamic, dynamic>>(), reason: at);
        expect((b as Map).containsKey(k), true, reason: '$at.$k is lost');
        same(a[k], b[k], '$at.$k');
      }
    } else {
      expect(b, a, reason: at);
    }
  }

  test('progress saved by version 1.0 is all there after the update', () {
    final c = readContent(), kv = MemoryKv()..data.addAll(was);
    final s = AppStore(kv, now: () => DateTime(2026, 12, 30, 9));
    expect(s.pin, '1234');
    expect(s.asksPin, true);
    expect(s.name, 'ليلى');
    expect(s.age, 12);
    expect(s.memorized(114), true);
    expect(s.album.length, 1);
    s.switchTo(1);
    expect(s.name, 'سامي');
    expect(s.girl, false);
    expect(s.memorized(112) && s.memorized(1), true);
    expect(s.started(93) && !s.memorized(93), true);
    expect(s.ayahOf(93), 5);
    expect(s.place(c)!.id, 93);
    expect(s.stars(112), 3);
    // the reciter who was taken out: App.reciter plays the first one instead
    expect(c.reciters.any((r) => r.key == s.reciter), false);
    // two stickers were in the book and keep their pictures, one still waits
    expect(s.stickers, 3);
    expect(s.album.map((x) => x.picture), ['sk-star', 'dy-rab']);
    expect(s.stickersToPlace, 1);
    s.addSticker('st-lion', 'صليت');
    expect(s.album.length, 3);
    s.countAyah();
    // and every field that was saved is still in the record
    for (final k in was.keys) {
      final a = jsonDecode(was[k]!) as Map, b = jsonDecode(kv.data[k]!) as Map;
      if (k == 'rabee.app') a['cur'] = 1;
      same(a, b, k);
    }
  });
}
