import 'package:rabee/core/content.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/screens/day.dart';

import 'helpers.dart';

void main() {
  final c = readContent();
  bool there(String f) => File(f).existsSync();
  bool pic(String p) => there('assets/web/img/$p.webp');

  test('every hadith, dhikr, story and picture of the day has its files', () {
    for (final h in c.hadiths) {
      expect(pic(h.picture), true, reason: h.title);
      expect(there(h.meaningVoice!), true, reason: h.title);
      if (h.voice != null) expect(there(h.voice!), true, reason: h.title);
    }
    for (final d in [...c.morning, ...c.evening, ...c.tasbih]) {
      if (d.voice != null) expect(there(d.voice!), true, reason: d.id);
    }
    for (final s in c.stories) {
      for (final girl in [false, true]) {
        for (var p = 0; p < s.length; p++) {
          expect(pic(s.picture(p, girl)), true, reason: '${s.title} $p');
          final v = s.voice(p, girl)!;
          expect(there(v.$1) && v.$3 > v.$2, true, reason: '${s.title} $p');
          expect(s.page(p, girl), isNot(contains(RegExp(r'[\[\]{}|]'))));
        }
        expect(s.lesson(girl), isNot(contains(RegExp(r'[\[\]{}|]'))));
      }
    }
    for (final s in c.companions) {
      for (var p = 0; p < s.pages.length; p++) {
        expect(pic(s.picture(p)), true, reason: s.title);
        final v = s.voice(p)!;
        expect(there(v.$1) && v.$3 > v.$2, true, reason: '${s.title} $p');
      }
    }
    for (final x in c.after) {
      if (x.verse) expect(there(x.voice!), true, reason: x.id);
      expect(x.text, isNotEmpty);
    }
    for (final x in [...c.friday, ...c.fridayHers]) {
      expect(pic(x.picture), true, reason: x.ar);
    }
    for (final i in [...dayItems.values.map((x) => x.$3), ...daySlots.map((x) => x.$3)]) {
      expect(pic(i), true, reason: i);
    }
    expect(readyDay.expand((s) => s).where((k) => !dayItems.containsKey(k)), isEmpty);
  });

  test('in English: every text is there, and only English recordings are heard with the stories', () {
    final arabic = RegExp('[\u0621-\u064A]');
    var heard = 0;
    for (final (i, s) in c.storiesEn.indexed) {
      expect(s.length, c.stories[i].length);
      for (final girl in [false, true]) {
        for (var p = 0; p < s.length; p++) {
          expect(s.page(p, girl), isNot(contains(RegExp(r'[\[\]{}|]'))));
          expect(s.page(p, girl), isNot(contains(arabic)));
          final v = s.voice(p, girl);
          if (v == null) continue;
          heard++;
          expect(v.$1, endsWith('${i}e_${girl ? 'g' : 'b'}.mp3'));
          expect(there(v.$1) && v.$3 > v.$2, true, reason: '$i $p');
        }
        expect('${s.title}${s.lesson(girl)}', isNot(contains(arabic)));
      }
    }
    expect(heard, greaterThan(50));
    expect(c.storiesEn[0].page(0, true), allOf(contains('Amal'), contains('She could')));
    for (final (i, s) in c.companionsEn.indexed) {
      expect('${s.title}${s.pages.join()}${s.lesson}${s.source}', isNot(contains(arabic)));
      expect(s.pages.length, c.companions[i].pages.length);
      for (var p = 0; p < s.pages.length; p++) {
        expect(s.voice(p)!.$1, endsWith('st/ce$i.mp3'));
        expect(there(s.voice(p)!.$1), true);
      }
    }
    for (final (i, h) in c.hadithsEn.indexed) {
      expect((h.text, h.voice, h.meaningVoice), (c.hadiths[i].text, c.hadiths[i].voice, null));
      expect('${h.title}${h.english}${h.meaning}', isNot(contains(arabic)));
    }
  });

  test('a girl hears the page of the story she sees', () {
    final s = c.stories[0];
    expect(s.voice(3, true)!.$1, endsWith('0_g.mp3'));
    expect(s.voice(3, true)!.$2, 45.92);
    expect(s.voice(2, true)!.$1, endsWith('0_g.mp3'));
    expect(s.voice(2, false)!.$1, endsWith('0_b.mp3'));
  });

  test('memorizing, hadith and five adhkar open the games', () {
    final s = newStore()..goal = 1;
    s.countAyah();
    expect(s.playOpen, false);
    s.hadithLearned(0);
    expect((s.hadithKnown(0), s.hadithNow(42)), (true, 1));
    var reached = 0;
    for (final d in c.morning.take(5)) {
      for (var i = 0; i < d.need; i++) {
        expect(s.playOpen, false);
        if (s.sayDhikr(d, c)) reached++;
      }
    }
    expect((reached, s.playOpen), (1, true));
  });

  test('the plan goes on the next day without its ticks, and changing it keeps the day before', () {
    var now = DateTime(2027, 1, 5, 9);
    final s = newStore(now: () => now);
    expect(s.plan, null);
    s.plan = readyDay;
    s
      ..tick(1, 'pray', true)
      ..tick(0, 'bed', true)
      ..tick(0, 'teeth', true);
    expect((s.prayed(0), s.habitOn('d2'), s.habitOn('d3')), (true, true, true));
    expect((s.ticked(0, 'teeth'), s.ticked(5, 'teeth')), (true, false));
    now = DateTime(2027, 1, 6, 9);
    expect(s.plan!.length, 6);
    expect((s.ticked(1, 'pray'), s.ticked(0, 'bed')), (false, false));
    s.plan = [for (final x in s.plan!) x.take(1).toList()];
    now = DateTime(2027, 1, 5, 20);
    expect(s.plan![0].length, 4);
  });

  test('the week starts on Sunday and one day can be marked later', () {
    final s = newStore(now: () => DateTime(2027, 1, 5));
    expect((s.week.first, s.week.last), ('2027-01-03', '2027-01-09'));
    s.setPrayed(2, true, '2027-01-04');
    expect((s.prayed(2, '2027-01-04'), s.prayed(2)), (true, false));
    expect(AppStore.habitId('sdua'), 'k_dua');
  });

  test('adhkar come in the order the family says them, also when two more are added', () {
    final c = readContent();
    String start(Dhikr d) => bare(d.text).split(' ').take(4).join(' ');
    for (final l in [c.morning, c.evening]) {
      expect(l.take(5).map(start).toList(), ['الله لا اله الا', 'قل هو الله احد', 'قل اعوذ برب الفلق', 'قل اعوذ برب الناس', 'رضيت بالله ربا وبالاسلام']);
      expect(l.skip(5).where((d) => !bare(d.text).startsWith('اللهم اني ا') && !bare(d.text).startsWith('اللهم ما ا')).take(2).map(start), [
        'حسبي الله لا اله',
        'بسم الله الذي لا',
      ]);
    }
    final j = jsonDecode(File('assets/data/content.json').readAsStringSync()) as Json;
    for (final (k, a, b) in [('morning', 'أصبحت', 'أصبح'), ('evening', 'أمسيت', 'أمسى')]) {
      j[k] = [
        {'id': 'x1', 'text': 'اللهم ما $b بي من نعمة', 'n': 1, 'audio': null},
        ...(j[k] as List).where((x) => !'${x['text']}'.startsWith('اللهم إني أ$a') && !'${x['text']}'.contains('أشهدك') && !'${x['text']}'.contains('من نعمة')),
        {'id': 'x2', 'text': 'اللهم إني $a أشهدك', 'n': 4, 'audio': null},
      ];
    }
    final n = Content.parse(jsonEncode(j));
    for (final l in [n.morning, n.evening]) {
      expect([l[4], l[5], l[6], l[7]].map((d) => bare(d.text).split(' ').first), ['رضيت', 'اللهم', 'اللهم', 'حسبي']);
      expect((l[5].id, l[6].id, l.length), ('x2', 'x1', c.morning.length + (c.morning.any((d) => d.text.contains('أشهدك')) ? 0 : 2)));
    }
  });
}
