import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/content.dart';
import 'package:rabee/core/race.dart';
import 'package:rabee/core/store.dart';

import 'helpers.dart';

void main() {
  final content = readContent();

  test('texts: 38 surahs with every ayah, meanings and teacher lines used by the app', () {
    expect(content.surahs.length, 38);
    expect(content.surahs.fold(0, (a, s) => a + s.verses.length), 571);
    expect(content.surahs.every((s) => s.sumAr != null && s.sumEn != null), true);
    for (final l in [
      'أحسنت',
      'ممتاز',
      'رائع',
      'ما شاء الله',
      'بارك الله فيك',
      'أنت بطل',
      'أنت بطلة',
      'دورك الآن كرر',
      'دورك الآن كرري',
      'حاول مرة أخرى أنت تستطيع',
      'حاولي مرة أخرى أنت تستطيعين',
    ]) {
      expect(content.sara[l], greaterThanOrEqualTo(133), reason: l);
    }
    for (final l in ['السلام عليكم', 'أهلا', 'أنا معلمتك. اختر ما نفعله اليوم', 'اختر سورة لنحفظها معا خطوة بخطوة', 'حفظت السورة']) {
      expect(content.teacher.containsKey(l), true, reason: l);
    }
  });

  test('progress is saved and read back; children are separate', () {
    final kv = MemoryKv();
    final s = AppStore(kv, now: () => day1)..setChild(name: 'أ', girl: true, age: 5);
    s.finishSurah(112);
    expect(s.addChild(), true);
    s.setChild(name: 'ب');
    expect(s.memorized(112), false);
    final again = AppStore(kv, now: () => day1);
    expect(again.name, 'ب');
    again.switchTo(1);
    expect(again.name, 'أ');
    expect(again.girl, true);
    expect(again.memorized(112), true);
    expect(again.addChild(), true);
    expect(again.addChild(), false);
  });

  test('a damaged record does not stop the app', () {
    final kv = MemoryKv()..data['rabee.app'] = '{oops';
    expect(AppStore(kv).lang, 'ar');
  });

  test('daily portion, streak and the play lock', () {
    var now = day1;
    final s = newStore(now: () => now)..goal = 2;
    expect(s.countAyah(), false);
    expect(s.countAyah(), true);
    expect(s.countAyah(), false);
    expect(s.portionDone, true);
    expect(s.playOpen, false);
    s.openToday(true);
    expect(s.playOpen, true);
    s.openToday(false);
    expect(s.playOpen, false);
    expect(s.streak, 1);
    now = now.add(const Duration(days: 1));
    expect(s.portionDone, false);
    expect(s.streak, 1);
    s
      ..countAyah()
      ..countAyah();
    expect(s.streak, 2);
    now = now.add(const Duration(days: 2));
    expect(s.streak, 0);
  });

  test('stars: listened, memorized, race', () {
    final s = newStore();
    s.keepPlace(112, heard: false);
    expect(s.stars(112), 0);
    s.keepPlace(112, heard: true);
    expect(s.stars(112), 1);
    s.finishSurah(112);
    expect(s.stars(112), 2);
    s.raceWon(112);
    expect(s.stars(112), 3);
    expect(s.next(content)!.id, 1);
  });

  test('the race can be finished on every surah and options always hold the right word', () {
    for (final surah in content.surahs) {
      final r = Race(surah, content.surahs, age: 6, random: Random(surah.id));
      while (!r.over) {
        expect(r.options.toSet().length, r.options.length);
        expect(r.options.length, 3);
        expect(r.options.contains(r.words[r.at].$1), true);
        expect(r.pick(r.words[r.at].$1), true);
      }
      expect(r.won, true);
    }
  });

  test('race mistakes lower the medal', () {
    final r = Race(content.surah(112), content.surahs, age: 6, random: Random(1));
    for (var i = 0; i < 3; i++) {
      expect(r.pick(r.options.firstWhere((o) => bare(o) != bare(r.words[r.at].$1))), false);
    }
    while (!r.over) {
      r.pick(r.words[r.at].$1);
    }
    expect((r.won, r.medal), (false, 2));
  });
}
