import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/lesson.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/teacher.dart';

import 'helpers.dart';

void main() {
  final content = readContent();
  final ikhlas = content.surah(112);

  (Lesson, SilentSound) make(store, {bool offline = false, surah}) {
    final sound = SilentSound(offline: offline);
    return (Lesson(surah: surah ?? ikhlas, store: store, sound: sound, teacher: Teacher(content, sound, store), reciter: content.reciters.first), sound);
  }

  test('the whole lesson: listen, five rounds for each ayah, linking, then memorized', () {
    fakeAsync((a) {
      final store = newStore();
      final (l, sound) = make(store);
      l.start();
      a.elapse(const Duration(minutes: 30));
      expect(l.phase, Phase.done);
      expect(store.memorized(112), true);
      expect(store.stars(112), 2);
      expect(store.ayahsToday, 4);
      final recited = sound.said.where((x) => x.startsWith('112:')).toList();
      // 4 to listen, 4 x 5 rounds, linking 1-2, 1-3, 1-4
      expect(recited.length, 4 + 20 + 2 + 3 + 4);
      expect(recited.take(4), ['112:1', '112:2', '112:3', '112:4']);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('the big button ends the child\'s turn at once', () {
    fakeAsync((a) {
      final (l, _) = make(newStore());
      l.start();
      a.elapse(const Duration(seconds: 11));
      expect(l.phase, Phase.repeat);
      expect(l.turn, Turn.child);
      expect(l.rep, 0);
      l.saidIt();
      a.elapse(const Duration(milliseconds: 100));
      expect(l.rep, 1);
      expect(l.turn, Turn.reciter);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('pause stops everything, going on continues from the same place', () {
    fakeAsync((a) {
      final (l, sound) = make(newStore());
      l.start();
      a.elapse(const Duration(seconds: 3));
      l.togglePause();
      a.elapse(const Duration(milliseconds: 300));
      final n = sound.said.length, cur = l.cur;
      a.elapse(const Duration(minutes: 10));
      expect(sound.said.length, n);
      expect(l.cur, cur);
      l.togglePause();
      a.elapse(const Duration(minutes: 30));
      expect(l.phase, Phase.done);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('pausing on the child\'s turn does not eat the time', () {
    fakeAsync((a) {
      final (l, _) = make(newStore());
      l.start();
      a.elapse(const Duration(seconds: 11));
      expect(l.turn, Turn.child);
      l.togglePause();
      a.elapse(const Duration(minutes: 5));
      expect(l.turn, Turn.child);
      expect(l.rep, 0);
      l.togglePause();
      a.elapse(const Duration(seconds: 4));
      expect(l.rep, 1);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('leaving and coming back goes on from the same ayah', () {
    fakeAsync((a) {
      final store = newStore();
      final (l, _) = make(store);
      l.start();
      while (l.ay < 2) {
        a.elapse(const Duration(seconds: 1));
      }
      l.dispose();
      a.elapse(const Duration(minutes: 2));
      final (again, _) = make(store);
      expect(again.phase, Phase.repeat);
      expect(again.ay, 2);
      again.dispose();
    });
  });

  test('without internet the child reads and taps, and nothing moves alone', () {
    fakeAsync((a) {
      final store = newStore();
      final (l, _) = make(store, offline: true);
      l.start();
      a.elapse(const Duration(minutes: 3));
      expect(l.silent, true);
      expect(l.phase, Phase.listen);
      expect(l.turn, Turn.child);
      for (var i = 0; i < 60 && l.phase != Phase.done; i++) {
        l.saidIt();
        a.elapse(const Duration(seconds: 4));
      }
      expect(l.phase, Phase.done);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('previous and start over', () {
    fakeAsync((a) {
      final (l, _) = make(newStore());
      l.start();
      while (!(l.ay == 1 && l.phase == Phase.repeat && l.turn == Turn.child)) {
        a.elapse(const Duration(milliseconds: 200));
      }
      l.previous();
      a.elapse(const Duration(milliseconds: 100));
      expect(l.ay, 0);
      l.restart();
      a.elapse(const Duration(milliseconds: 100));
      expect(l.phase, Phase.listen);
      expect(l.cur, 0);
      a.elapse(const Duration(minutes: 30));
      expect(l.phase, Phase.done);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('reviewing a memorized surah keeps it memorized', () {
    fakeAsync((a) {
      final store = newStore()..finishSurah(112);
      final (l, _) = make(store);
      expect(l.phase, Phase.listen);
      l.start();
      a.elapse(const Duration(seconds: 30));
      expect(store.memorized(112), true);
      l.dispose();
      a.elapse(const Duration(minutes: 2));
    });
  });

  test('more words hide on every round, never on the first two', () {
    expect([0, 1, 2, 3].map((l) => List.generate(6, (k) => Lesson.hidden(l, k)).where((h) => h).length), [0, 2, 4, 5]);
  });
}
