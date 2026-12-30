import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/facts.dart';
import 'package:rabee/core/lesson.dart';
import 'package:rabee/core/recite.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/core/teacher.dart';
import 'package:rabee/screens/hadith.dart';
import 'package:rabee/screens/home.dart';
import 'package:rabee/screens/lesson.dart';
import 'package:rabee/screens/map.dart';
import 'package:rabee/screens/meanings.dart';
import 'package:rabee/screens/recite.dart';
import 'package:rabee/screens/self_check.dart';
import 'package:rabee/screens/surah.dart';
import 'package:rabee/widgets/kid.dart';
import 'package:rabee/widgets/pin.dart';

import 'helpers.dart';
import 'look.dart';
import 'recite_test.dart' show FakeEar;
import 'screens_test.dart' show fits;

/// The memorizing page and what opens from it: the same as quran.js in the web app.
void main() {
  setUpAll(fonts);
  setUp(Recital.forget);
  final ikhlas = content.surah(112), nas = content.surah(114);
  const phone = Size(390, 844);
  Future<void> go(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
  }

  Future<void> tap(WidgetTester t, String label) async {
    // in the lesson, all but the one big button waits behind the light bulb
    if (find.bySemanticsLabel(label).evaluate().isEmpty) {
      await t.tap(find.bySemanticsLabel(RegExp(r'^(خيارات|Options)$')).last);
      await go(t);
    }
    await t.tap(find.bySemanticsLabel(label).last);
    await go(t);
  }

  Lesson lesson(WidgetTester t) => (t.state(find.byType(LessonScreen, skipOffstage: false)) as dynamic).lesson as Lesson;

  group('facts', () {
    test('every surah has its line and what it is about', () {
      final s = newStore();
      expect(surahLine(s, nas), 'مكية · 6 آيات · رقمها 114');
      expect(surahLine(s, content.surah(100)), 'مكية · 11 آية · رقمها 100');
      expect([
        for (final q in content.surahs)
          if (madani(q)) q.id,
      ], unorderedEquals([98, 99, 110]));
      for (final q in content.surahs) {
        expect(q.sumAr, isNotEmpty);
        expect(aboutLine(q), startsWith('سورة ${q.ar}. '));
      }
      expect(reasons.keys.every((id) => content.surahs.any((q) => q.id == id)), isTrue);
      expect(reasons.values.every((r) => r.ar.isNotEmpty && r.source.isNotEmpty && r.sourceEn.isNotEmpty), isTrue);
    });
    test('hadith 14 shows how it begins', () {
      expect(content.hadiths[13].text, 'لا يحل دم امرئ مسلم إلا بإحدى ثلاث...');
      expect(content.hadiths[13].voice, isNull);
      expect(content.hadiths[13].meaning, 'حياة كل إنسان غالية، فلا نؤذي أحدا.');
    });
  });

  group('the record', () {
    test('a child who had the removed reciter gets the first one and keeps everything', () async {
      expect(content.reciters.map((r) => r.key), ['yasser', 'minshawi', 'maher', 'tunaiji']);
      expect(content.reciters.last.folder, 'khalefa_al_tunaiji_64kbps');
      final s = newStore()
        ..finishSurah(114)
        ..keepPlace(112, heard: true, ayah: 2)
        ..reciter = 'alafasy';
      expect((s.memorized(114), s.ayahOf(112), s.stars(114)), (true, 2, 2));
    });
    test('the place to go on from is that of the last lesson', () {
      final s = newStore();
      expect((s.place(content), s.lastMemorized(content)), (null, null));
      s
        ..keepPlace(112, heard: true, ayah: 1)
        ..keepPlace(113, heard: true, ayah: 3)
        ..keepPlace(112, heard: true, ayah: 2);
      expect((s.place(content)!.id, s.next(content)!.id, s.ayahOf(112)), (112, 112, 2));
      s.finishSurah(112);
      expect((s.place(content)!.id, s.lastMemorized(content)!.id), (113, 112));
    });
    test('the surah memorized on the latest day is offered again, and a review lasts one day', () {
      var now = day1;
      final s = newStore(now: () => now)..finishSurah(108);
      now = now.add(const Duration(days: 1));
      s.finishSurah(114);
      expect(s.lastMemorized(content)!.id, 114);
      s.review(114);
      expect((s.reviewed(114), s.reviewed(108)), (true, false));
      now = now.add(const Duration(days: 1));
      expect(s.reviewed(114), isFalse);
    });
    test('finishing the portion counts once and does not invent ayahs', () {
      final s = newStore()..countAyah();
      expect((s.portionDone, s.finishPortion(), s.finishPortion()), (false, true, false));
      expect((s.portionDone, s.stepDone('w'), s.ayahsToday, s.stickers, s.streak), (true, true, 1, 1, 1));
      for (var i = 0; i < 6; i++) {
        expect(s.countAyah(), isFalse);
      }
      expect(s.stickers, 1);
    });
  });

  testWidgets('the numbers, the next ayah, hiding and the whole surah', (t) async {
    final s = newStore()..keepPlace(114, heard: true);
    await open(t, s, LessonScreen(surah: nas));
    final l = lesson(t);
    expect(find.textContaining('مكية · رقمها 114'), findsOneWidget);
    await tap(t, 'الآية التالية');
    expect((l.phase, l.ay, l.cur, s.ayahOf(114)), (Phase.repeat, 1, 1, 1));
    await tap(t, 'الآية 5');
    expect(l.ay, 4);
    await tap(t, 'أخف الآية');
    expect((l.hides, l.turn), (true, Turn.reciter));
    await tap(t, 'أظهر الآية');
    expect(l.hides, isFalse);
    await tap(t, 'السورة كاملة');
    expect((find.byType(WholeSurahScreen).evaluate().length, l.paused), (1, true));
    await tap(t, 'إلى الدرس');
    expect((find.byType(WholeSurahScreen).evaluate().length, l.paused, l.ay), (0, false, 4));
    await tap(t, 'الآية 6');
    expect((l.ay, l.hasNext), (5, false));
    await close(t);
  });

  testWidgets('a reciter chosen in the lesson reads the same ayah at once', (t) async {
    final s = newStore()..keepPlace(114, heard: true, ayah: 2), sound = SilentSound();
    await open(t, s, LessonScreen(surah: nas), sound: sound);
    await tap(t, 'القارئ');
    expect(find.text('مشاري العفاسي'), findsNothing);
    await picture(t, 'reciter-phone-ar');
    await tap(t, 'اسمع خليفة الطنيجي');
    expect(sound.said.last, '112:1');
    await tap(t, 'خليفة الطنيجي');
    final l = lesson(t);
    expect((s.reciter, l.reciter.key, l.ay, l.paused, sound.said.last), ('tunaiji', 'tunaiji', 2, false, '114:3'));
    await t.pump(const Duration(seconds: 3));
    expect((l.turn, l.rep), (Turn.child, 0));
    await close(t);
  });

  testWidgets('the portion: a question when it is not reached, no code, then the hadith', (t) async {
    final s = newStore(), sound = SilentSound();
    await open(t, s, HomeScreen(onNewChild: () {}), sound: sound);
    await t.tap(find.text('أحفظ القرآن'));
    await go(t);
    expect(find.byType(MapScreen), findsOneWidget);
    await tap(t, 'سورة الناس');
    await tap(t, 'أنجزت حفظ ورد اليوم، \u20660 / 5\u2069');
    expect(find.text('هل حفظت ورد اليوم؟'), findsOneWidget);
    await picture(t, 'portion-phone-ar');
    await tap(t, 'أكمل الحفظ');
    expect((lesson(t).paused, s.portionDone), (false, false));
    await tap(t, 'أنجزت حفظ ورد اليوم، \u20660 / 5\u2069');
    await tap(t, 'نعم، أنجزته');
    expect(find.byType(PinPad), findsNothing);
    expect((find.byType(HadithScreen).evaluate().length, s.portionDone), (1, true));
    expect(find.textContaining('والآن حديث اليوم'), findsOneWidget);
    await picture(t, 'portion-done-phone-ar');
    await t.pump(const Duration(seconds: 3));
    expect(find.byType(LessonScreen, skipOffstage: false), findsNothing);
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('والآن حديث اليوم'), findsNothing);
    expect(sound.said, contains('assets/web/hs/1.mp3'));
    await tap(t, 'رجوع');
    await go(t);
    expect(find.byType(HomeScreen), findsOneWidget);
    await close(t);
  });

  testWidgets('when the portion was reached nothing is asked', (t) async {
    final s = newStore()..goal = 1;
    s.countAyah();
    await open(t, s, LessonScreen(surah: nas));
    await tap(t, 'أنجزت حفظ ورد اليوم، \u20661 / 1\u2069');
    expect(find.byType(HadithScreen), findsOneWidget);
    await close(t);
  });

  testWidgets('checking oneself: a word, the ayah, once more at the end, stars', (t) async {
    final s = newStore()
      ..finishSurah(112)
      ..keepPlace(114, heard: true, ayah: 2);
    await open(t, s, SelfScreen(surah: ikhlas, from: 0, to: 3));
    expect(find.text('قل الآية 1 من حفظك'), findsOneWidget);
    await tap(t, 'ساعدني بكلمة');
    expect(find.bySemanticsLabel('كلمة مخفية'), findsNWidgets(3));
    await tap(t, 'قلتها، أرني الآية');
    expect(find.bySemanticsLabel('كلمة مخفية'), findsNothing);
    await tap(t, 'أعيدها');
    for (final n in [2, 3, 4, 1]) {
      expect(find.text('قل الآية $n من حفظك'), findsOneWidget);
      await tap(t, 'قلتها، أرني الآية');
      await tap(t, 'قلتها صحيحة');
    }
    expect(find.textContaining('سمعت 4 آيات، وأعدت ما نسيته'), findsOneWidget);
    expect(t.widget<Stars>(find.byType(Stars)).n, 3); // the third star of the surah: at most two repeats
    expect((s.memorized(112), s.reviewed(112), s.stars(112)), (true, true, 3));
    await tap(t, 'آية 4');
    expect(find.text('قل الآية 4 من حفظك'), findsOneWidget);
    await close(t);
    // three repeats: a review, without the star
    s.finishSurah(108);
    await open(t, s, SelfScreen(surah: content.surah(108), from: 0, to: 2));
    for (final x in ['أعيدها', 'أعيدها', 'أعيدها', 'قلتها صحيحة', 'قلتها صحيحة', 'قلتها صحيحة']) {
      await tap(t, 'قلتها، أرني الآية');
      await tap(t, x);
    }
    expect((s.reviewed(108), s.stars(108)), (true, 2));
    await close(t);
    // from the lesson, the part is the ayah that is being learned
    await open(t, s, LessonScreen(surah: nas));
    await tap(t, 'أسمع لنفسي بالأزرار');
    expect(find.text('قل الآية 3 من حفظك'), findsOneWidget);
    expect(find.text('من 1 إلى 3'), findsOneWidget);
    await tap(t, 'رجوع');
    expect((lesson(t).paused, lesson(t).ay), (false, 2));
    await close(t);
  });

  testWidgets('a phone that cannot hear offers the check with buttons', (t) async {
    final e = ear = FakeEar();
    final s = newStore()..mic = true;
    await open(t, s, ReciteScreen(surah: ikhlas), size: const Size(320, 568));
    await tap(t, 'آية 1');
    await tap(t, 'اسمع تلاوتي');
    e.end!(EarStop.done);
    await go(t);
    e.say!('قل');
    await go(t);
    expect(find.text('أسمعك، أكمل'), findsOneWidget);
    await tap(t, 'السورة كاملة');
    await tap(t, 'اسمع تلاوتي');
    e.end!(EarStop.offline);
    await go(t);
    expect(find.text('نحتاج إلى الإنترنت لسماع التلاوة'), findsOneWidget);
    await picture(t, 'recite-offline-small-ar');
    await tap(t, 'أسمع لنفسي بالأزرار');
    expect((find.byType(SelfScreen).evaluate().length, find.byType(ReciteScreen).evaluate().length), (1, 0));
    await close(t);
  });

  testWidgets('about the surah, then its words, and the lesson goes on', (t) async {
    final s = newStore();
    await open(t, s, LessonScreen(surah: nas));
    await tap(t, 'عن السورة');
    expect(find.bySemanticsLabel('استمع'), findsOneWidget);
    expect(lesson(t).paused, isTrue);
    await tap(t, 'معاني الكلمات');
    expect(find.byType(MeaningScreen), findsOneWidget);
    await tap(t, 'رجوع');
    expect((find.byType(MeaningScreen).evaluate().length, lesson(t).paused), (0, false));
    await close(t);
  });

  test('the meaning of every surah is recorded, word for word', () {
    final s = newStore(), c = readContent(), teacher = Teacher(c, SilentSound(), s);
    expect(c.surahs.length, 38);
    expect([for (final q in c.surahs) c.sara[aboutLine(q)]]..sort(), [for (var i = 342; i < 380; i++) i]);
    expect(c.surahs.every((q) => teacher.hears(aboutLine(q))), isTrue);
    for (var i = 342; i < 380; i++) {
      expect(File('assets/web/sara/$i.mp3').lengthSync(), greaterThan(8000), reason: '$i');
    }
  });

  testWidgets('the whole text of hadith 14 opens with the parents\' code', (t) async {
    final s = newStore();
    await open(t, s, const HadithScreen(index: 13), size: const Size(320, 568));
    fits(t);
    await picture(t, 'hadith14-small-ar');
    await tap(t, 'للوالدين: نص الحديث كاملا');
    expect(find.byType(PinPad), findsOneWidget);
    expect(find.textContaining('المفارق للجماعة'), findsNothing);
    for (final d in '1234'.split('')) {
      await t.tap(find.descendant(of: find.byType(PinPad), matching: find.text(d)));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pump(const Duration(seconds: 1));
    await go(t);
    expect(find.textContaining('المفارق للجماعة'), findsOneWidget);
    fits(t);
    await picture(t, 'hadith14-full-small-ar');
    await t.tap(find.text('إغلاق'));
    await go(t);
    expect(find.textContaining('المفارق للجماعة'), findsNothing);
    await close(t);
  });

  for (final lang in ['ar', 'en']) {
    for (final (name, size) in [('small', const Size(320, 568)), ('se', const Size(390, 664)), ('phone', phone), ('tablet', const Size(834, 1112))]) {
      testWidgets('everything fits: $name $lang', (t) async {
        final ar = lang == 'ar';
        AppStore store() => newStore(lang: lang, girl: ar, name: ar ? 'ليلى' : 'Layla')..mic = true;
        Future<void> look(String x) async {
          fits(t);
          expect(t.takeException(), isNull);
          await picture(t, '$x-$name-$lang');
        }

        // a short, a long and the longest surah; the child's turn with the button and the bar of time
        for (final (id, ay) in [(114, 2), (98, 7), (79, 24)]) {
          await open(
            t,
            store()..keepPlace(id, heard: true, ayah: ay),
            LessonScreen(key: UniqueKey(), surah: content.surah(id)),
            size: size,
          );
          await look('lesson-$id');
          await t.pump(const Duration(milliseconds: 1800));
          expect(lesson(t).turn, Turn.child);
          await look('lesson-turn-$id');
        }
        lesson(t).toggleHide();
        lesson(t).togglePause();
        await go(t);
        await look('lesson-hidden');
        for (final id in [114, 96, 80]) {
          await open(
            t,
            store(),
            LessonScreen(key: UniqueKey(), surah: content.surah(id)),
            size: size,
          );
          await tap(t, ar ? 'عن السورة' : 'About');
          await look('info-$id');
          await close(t);
        }
        await open(t, store(), WholeSurahScreen(surah: content.surah(98), now: 2), size: size);
        await look('whole');
        await open(
          t,
          store(),
          WholeSurahScreen(key: UniqueKey(), surah: content.surah(79), now: 24),
          size: size,
        );
        await look('whole-79');
        await open(
          t,
          store(),
          LessonScreen(key: UniqueKey(), surah: nas),
          size: size,
        );
        await tap(t, ar ? 'القارئ' : 'Reciter');
        await look('reciter');
        await close(t);

        final e = ear = FakeEar();
        await open(
          t,
          store(),
          ReciteScreen(key: UniqueKey(), surah: nas, from: 2, to: 3, ay: 2),
          size: size,
        );
        await look('recite');
        await tap(t, ar ? 'اسمع تلاوتي' : 'Hear me recite');
        e.end!(EarStop.failed);
        await go(t);
        for (var i = 0; i < 4 && find.bySemanticsLabel(ar ? 'أسمع لنفسي بالأزرار' : 'Check myself with buttons').evaluate().isEmpty; i++) {
          e.end!(EarStop.failed);
          await go(t);
        }
        await look('recite-cannot');

        await open(
          t,
          store(),
          SelfScreen(key: UniqueKey(), surah: nas, from: 0, to: 0, ay: 2),
          size: size,
        );
        await tap(t, ar ? 'ساعدني بكلمة' : 'Give me a word');
        await look('self');
        await tap(t, ar ? 'قلتها، أرني الآية' : 'I said it, show me');
        await look('self-open');
        await tap(t, ar ? 'قلتها صحيحة' : 'I was right');
        await go(t);
        await look('self-end');
        await close(t);

        await open(
          t,
          store()
            ..finishSurah(1)
            ..keepPlace(114, heard: true, ayah: 2),
          MapScreen(key: UniqueKey()),
          size: size,
        );
        expect(t.takeException(), isNull);
        await picture(t, 'map-$name-$lang');
        await open(t, store(), MapScreen(key: UniqueKey()), size: size);
        await picture(t, 'map-new-$name-$lang');
        expect(t.takeException(), isNull);
        await close(t);
      });
    }
  }
}
