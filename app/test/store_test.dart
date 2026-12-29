import 'package:rabee/screens/setup.dart';

import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/content.dart';
import 'package:rabee/core/race.dart';
import 'package:rabee/core/reminders.dart';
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

  test('a lock made before the steps are done does not outlive them', () {
    final c = readContent(), s = newStore()..goal = 1;
    s.openToday(true);
    s.openToday(false);
    s.countAyah();
    s.hadithLearned(0);
    for (final d in c.morning.take(AppStore.adhkarADay)) {
      for (var i = 0; i < d.need; i++) {
        s.sayDhikr(d, c);
      }
    }
    expect((s.stepsDone, s.playOpen, s.closedByParent), (true, true, false));
    // what an earlier version kept
    s.log()['lk'] = 1;
    expect(s.playOpen, true);
    // a parent closes them after the steps
    s.openToday(false);
    expect((s.playOpen, s.closedByParent), (false, true));
    s.openToday(true);
    expect(s.playOpen, true);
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

  test('time for play: counted, over, and a little more from a parent', () {
    final s = newStore()..limit = 15;
    s.used(890);
    expect(s.timeUp, false);
    s.used(10);
    expect(s.timeUp, true);
    s.moreTime(15);
    expect(s.timeUp, false);
    s.used(15 * 60);
    expect(s.timeUp, true);
    s.moreTime(15);
    expect(s.timeUp, false);
    s.limit = 0;
    s.used(99999);
    expect(s.timeUp, false);
  });

  test('the week in numbers, and the next hour of the reminder', () {
    final s = newStore();
    for (var i = 0; i < 6; i++) {
      s.countAyah();
    }
    s.setPrayed(0, true);
    s.setPrayed(3, true);
    final w = s.weekReport;
    expect((w.ayahs, w.portions, w.hadiths, w.prayers), (6, 1, 0, 2));
    expect(nextAt(DateTime(2027, 1, 31, 16, 59), 17 * 60), DateTime(2027, 1, 31, 17));
    expect(nextAt(DateTime(2027, 1, 31, 17), 17 * 60), DateTime(2027, 2, 1, 17));
  });

  test('a goal: days are kept as in the web app, a missed day can be filled, and the last one opens the gift', () {
    var now = DateTime(2027, 1, 5, 10);
    final kv = MemoryKv(), s = AppStore(kv, now: () => now)..addGoal(' هدفي ', 'sk:star', 7);
    s.setPrize(s.goals.single, 'لعبة');
    for (var i = 0; i < 7; i++) {
      now = DateTime(2027, 1, 5 + i, 10);
      final g = s.goals.single;
      expect(g.at, i);
      expect(s.markGoal(g, i + 1), false);
      expect(g.did(i + 1), false);
      if (i != 3) expect(s.markGoal(g, i), false);
    }
    final raw = (jsonDecode(kv.read('rabee.child.1')!) as Map)['fg'] as List;
    expect((raw[0]['n'], raw[0]['e'], raw[0]['d'], raw[0]['s'], raw[0]['prize'], (raw[0]['k'] as Map).length), ('هدفي', 'sk:star', 7, '2027-01-05', 'لعبة', 6));
    expect((raw[0]['k'] as Map).keys.first, '2027-01-05');
    now = DateTime(2027, 1, 13);
    final g = s.goals.single;
    expect((g.ended, g.complete, g.done), (true, false, 6));
    expect(s.markGoal(g, 3), true);
    s.endGoal(g, again: true);
    expect((s.goals.single.done, s.goals.single.prize, s.goals.single.at), (0, 'لعبة', 0));
  });

  test('own things and the reward of the week use the fields of the web app', () {
    var now = DateTime(2027, 1, 9, 10); // a Saturday
    final kv = MemoryKv(), s = AppStore(kv, now: () => now)..setChild(age: 6);
    final id = s.addOwn('أسقي الورد', 'p:hb-plant', slot: 4);
    expect((s.ownName(id), s.ownPicture(id), s.ownIds.single), ('أسقي الورد', 'p:hb-plant', id));
    expect(s.rewardDue, false);
    s.hadithLearned(0);
    expect(s.rewardDue, true);
    s.chooseReward(s.rewards[2]);
    expect((s.reward, s.rewardWaits, s.rewardDue), (s.rewards[2], s.rewards[2], false));
    final raw = jsonDecode(kv.read('rabee.child.1')!) as Map;
    expect((raw['rewW'], raw['rewP'], raw['pending'], raw['custom'][0]['t']), ('2027-01-03', s.rewards[2], s.rewards[2], 'nt'));
    s.rewardGiven();
    now = DateTime(2027, 1, 10, 10);
    s.hadithLearned(1);
    expect((s.reward, s.rewardDue, s.rewardWaits), (null, true, null));
  });

  test('a typed age is from 2 to 15, with any digits', () {
    expect(
      [
        for (final x in ['1', '2', '15', '16', '١٢', '', 'a']) readAge(x),
      ],
      [null, 2, 15, null, 12, null, null],
    );
  });

  test('the parent\'s card is kept for the phone, and the week of every child can be read without changing who plays', () {
    final kv = MemoryKv(), s = AppStore(kv, now: () => day1)..setChild(name: 'سالم', girl: false);
    s.setParent(role: 'mother', name: ' أم سالم ', pic: 'sk-moon');
    s.setPrayed(0, true, s.today);
    final first = s.currentId;
    s.addChild();
    s.setChild(name: 'مريم', girl: true);
    expect((s.weekReport.prayers, s.ofChild(first, () => s.weekReport.prayers), s.name), (0, 1, 'مريم'));
    final again = AppStore(kv, now: () => day1);
    expect((again.parentRole, again.parentName, again.parentPic), ('mother', 'أم سالم', 'sk-moon'));
  });

  test('after the prayer, Friday and the names of Allah are kept in the web app\'s fields', () {
    final c = readContent(), kv = MemoryKv();
    var now = DateTime(2026, 12, 24, 10);
    final s = AppStore(kv, now: () => now)..setChild(name: 'سالم', girl: false);
    expect((c.names.length, c.after.length, c.friday.length, c.after.where((x) => x.verse).length), (99, 10, 8, 4));
    expect((s.isFriday, s.daysToFriday), (false, 1));
    now = DateTime(2026, 12, 25, 10);
    expect((s.isFriday, s.daysToFriday), (true, 0));
    var done = 0;
    for (final x in c.after) {
      for (var i = 0; i < x.times; i++) {
        if (s.sayAfter(x, c.after)) done++;
      }
    }
    expect((done, s.afterRounds, s.afterSaid('sub')), (1, 1, 0));
    s.sayAfter(c.after.first, c.after);
    s.setFriday('ghusl', true);
    s.seeName(4);
    final d = jsonDecode(kv.data['rabee.child.1']!) as Json, log = (d['log'] as Json)[s.today] as Json;
    expect(log['ap'], {
      'd': 1,
      'n': {'ist': 1},
    });
    expect((log['fr'], d['nms']).toString(), '({ghusl: 1}, {4: 1})');
    expect((s.fridayDone('ghusl'), s.nameSeen(4), s.nameSeen(5), s.namesSeen), (true, true, false, 1));
    now = DateTime(2026, 12, 26, 10);
    expect((s.fridayDone('ghusl'), s.daysToFriday, s.afterRounds), (false, 6, 0));
  });

  test('an old choice of a surah for the river game is ignored, and the review days beside it stay', () {
    final kv = MemoryKv(), s = AppStore(kv, now: () => day1)..setChild(name: 'سالم', girl: false);
    s
      ..finishSurah(112)
      ..review(112);
    final key = kv.data.keys.firstWhere((k) => kv.data[k]!.contains('"rv"'));
    kv.data[key] = kv.data[key]!.replaceFirst('"rv":{', '"rv":{"m":"surah","su":78,"r":"alafasy",');
    final again = AppStore(kv, now: () => day1);
    expect((again.reviewed(112), again.reviewed(78), again.memorized(112)), (true, false, true));
    again.review(112);
    expect(kv.data[key], contains('"m":"surah"'));
  });
  test('names of the surahs are spelled without a hamza where it is not said', () {
    expect({for (final q in readContent().surahs) q.id: q.ar}, allOf(containsPair(84, 'الانشقاق'), containsPair(82, 'الانفطار')));
  });
}
