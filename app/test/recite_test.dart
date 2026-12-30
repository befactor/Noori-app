import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/recite.dart';
import 'package:rabee/screens/lesson.dart';
import 'package:rabee/screens/parents.dart';
import 'package:rabee/screens/recite.dart';
import 'package:rabee/widgets/kid.dart';

import 'helpers.dart';
import 'look.dart';

/// Hears what the test says.
class FakeEar implements Ear {
  FakeEar({this.allowed = true, this.local = true});
  bool allowed, local, other = false;
  int opened = 0, sessions = 0;
  final tried = <bool>[];
  void Function(String)? say;
  void Function(EarStop)? end;
  @override
  Future<bool> open() async {
    opened++;
    return allowed;
  }

  @override
  Future<void> listen({
    required bool local,
    required List<String> words,
    required void Function(String said) heard,
    required void Function(EarStop why) ended,
  }) async {
    sessions++;
    tried.add(local);
    if (local && !this.local) return ended(EarStop.language);
    say = heard;
    end = ended;
  }

  @override
  Future<bool> otherArabic() async => other;

  @override
  Future<void> stop() async {
    final e = end;
    end = null;
    e?.call(EarStop.done);
  }
}

void main() {
  setUpAll(fonts);
  final content = readContent();
  final ikhlas = content.surah(112), kawthar = content.surah(108), nas = content.surah(114);
  const said = 'بسم الله الرحمن الرحيم';

  group('comparing', () {
    bool all(List<String> v, String s) => compareWords(v, s).every((w) => w);
    test('a right recitation in ordinary spelling', () {
      expect(all(ikhlas.verses, 'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد'), isTrue);
      expect(all(kawthar.verses, 'إنا أعطيناك الكوثر فصل لربك وانحر إن شانئك هو الأبتر'), isTrue);
      expect(
        all(
          content.surah(1).verses,
          '$said الحمد لله رب العالمين الرحمن الرحيم مالك يوم الدين إياك نعبد وإياك نستعين اهدنا الصراط المستقيم صراط الذين أنعمت عليهم غير المغضوب عليهم ولا الضالين',
        ),
        isTrue,
      );
    });
    test('words that a phone joins or cuts are still right', () {
      expect(all(ikhlas.verses, 'قل هو الله احد الله الصمد لميلد ولم يولد ولم يكن له كفواً أحد'), isTrue);
      expect(all(content.surah(109).verses.sublist(0, 1), 'قل يا ايها الكافرون'), isTrue);
    });
    test('a word that is left out or changed is found, and only that word', () {
      final r = compareWords(ikhlas.verses, 'قل هو الله احد الله لم يلد ولم يولد ولم يكن له كفوا احد');
      expect(
        [
          for (final (i, ok) in r.indexed)
            if (!ok) i,
        ],
        [5],
      );
      final q = compareWords(nas.verses.sublist(0, 2), 'قل اعوذ برب الفلق ملك الناس');
      expect(q[3], isFalse);
      expect(q.where((w) => !w), hasLength(1));
    });
    test('while the child is still reciting, only the start is right', () {
      final r = compareWords(ikhlas.verses, 'قل هو الله احد الله');
      expect(
        [
          for (final (i, ok) in r.indexed)
            if (ok) i,
        ],
        [0, 1, 2, 3, 4],
      );
    });
    test('nothing heard, or something else', () {
      expect(compareWords(ikhlas.verses, '').any((w) => w), isFalse);
      expect(compareWords(ikhlas.verses, 'اريد ان العب بالكرة الان').where((w) => w).length, lessThan(3));
    });
    test('the longest surahs are compared quickly', () {
      final v = content.surah(79).verses, t = Stopwatch()..start();
      expect(compareWords(v, v.map(plainLetters).join(' ')).every((w) => w), isTrue);
      expect(t.elapsedMilliseconds, lessThan(1500));
    });
  });

  group('listening', () {
    setUp(Recital.forget);
    test('goes on when the phone stops at a breath, and ends when all is right', () async {
      final e = FakeEar(), r = Recital(ikhlas.verses, by: e);
      await r.start();
      e.say!('قل هو الله احد الله الصمد');
      e.end!(EarStop.done);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(e.sessions, 2);
      expect(r.state, Hearing.listening);
      e.say!('لم يلد ولم يولد ولم يكن له كفوا احد');
      expect(r.state, Hearing.done);
      expect(r.right, isTrue);
      r.dispose();
    });
    test('a phone that cannot do it alone uses its own service', () async {
      final e = FakeEar(local: false), r = Recital(ikhlas.verses, by: e);
      await r.start();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(e.tried.last, isFalse);
      expect(r.state, Hearing.listening);
      r.dispose();
    });
    test('silence, refusal and no internet are told apart', () async {
      final e = FakeEar(), r = Recital(ikhlas.verses, by: e);
      await r.start();
      // the first empty answer comes from the phone alone and is no silence; then three real ones
      for (var i = 0; i < 4; i++) {
        expect(r.state, Hearing.listening);
        await Future<void>.delayed(const Duration(milliseconds: 1600));
        e.end!(EarStop.done);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      expect(e.tried, [true, false, false, false]);
      expect(r.state, Hearing.nothing);
      await r.start();
      e.end!(EarStop.offline);
      expect(r.state, Hearing.offline);
      e.allowed = false;
      await r.start();
      expect(r.state, Hearing.denied);
      r.dispose();
    });
    test('the phone alone hears nothing, then its normal service hears the child', () {
      for (final why in [EarStop.done, EarStop.failed, EarStop.offline]) {
        fakeAsync((a) {
          Recital.forget();
          final e = FakeEar(), r = Recital(ikhlas.verses, by: e)..start();
          a.elapse(const Duration(seconds: 5));
          e.end!(why);
          a.elapse(const Duration(milliseconds: 300));
          expect(e.tried, [true, false]);
          expect(r.state, Hearing.listening);
          e.say!('قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد');
          expect(r.right, isTrue);
          r.dispose();
          // this phone is known from now on
          final again = Recital(ikhlas.verses, by: e)..start();
          a.flushMicrotasks();
          expect(e.tried.last, isFalse);
          again.dispose();
          a.elapse(const Duration(seconds: 5));
        });
      }
    });
    test('a phone that has heard words alone stays alone in a silence', () {
      fakeAsync((a) {
        final e = FakeEar(), r = Recital(ikhlas.verses, by: e)..start();
        a.flushMicrotasks();
        e.say!('قل هو');
        e.end!(EarStop.done);
        a.elapse(const Duration(seconds: 3));
        e.end!(EarStop.done);
        a.elapse(const Duration(seconds: 1));
        expect(e.tried, [true, true, true]);
        r.dispose();
        a.elapse(const Duration(seconds: 5));
      });
    });
    test('a phone that begins its text again after a breath loses nothing', () {
      fakeAsync((a) {
        final e = FakeEar(), r = Recital(ikhlas.verses, by: e)..start();
        a.flushMicrotasks();
        e.say!('قل هو الله احد الله الصمد');
        e.say!('');
        e.say!('لم');
        expect(r.words.take(6), everyElement(isTrue));
        e.say!('لم يلد ولم يولد ولم يكن له كفوا احد');
        expect(r.right, isTrue);
        r.dispose();
        a.elapse(const Duration(seconds: 5));
      });
    });
    test('a phone that only corrects its text does not count it twice', () {
      fakeAsync((a) {
        final e = FakeEar(), r = Recital(ikhlas.verses, by: e)..start();
        a.flushMicrotasks();
        e.say!('قل هو الله احد');
        e.say!('قل');
        expect(r.words.where((w) => w), hasLength(1));
        r.dispose();
        a.elapse(const Duration(seconds: 5));
      });
    });
    test('answers that come at once without a word are a service that fails, not silence', () {
      fakeAsync((a) {
        final e = FakeEar(), r = Recital(ikhlas.verses, by: e)..start();
        a.flushMicrotasks();
        for (var i = 0; i < 4; i++) {
          expect(r.state, Hearing.listening);
          a.elapse(const Duration(milliseconds: 300));
          e.end!(EarStop.done);
          a.elapse(const Duration(milliseconds: 300));
        }
        expect(r.state, Hearing.failed);
        r.dispose();
        a.elapse(const Duration(seconds: 5));
      });
    });
    test('Saudi Arabic is refused: another Arabic of the phone, then no more', () {
      fakeAsync((a) {
        final e = FakeEar()..other = true, r = Recital(ikhlas.verses, by: e)..start();
        a.flushMicrotasks();
        for (final (sessions, state) in [(2, Hearing.listening), (3, Hearing.listening), (3, Hearing.failed)]) {
          e.end!(EarStop.language);
          a.elapse(const Duration(milliseconds: 300));
          expect((e.sessions, r.state), (sessions, state));
        }
        r.dispose();
        a.elapse(const Duration(seconds: 5));
      });
    });
  });

  for (final lang in ['ar', 'en']) {
    for (final (name, size) in [('small', const Size(320, 568)), ('phone', const Size(390, 844)), ('tablet', const Size(834, 1112))]) {
      testWidgets('the recitation screen $name $lang', (t) async {
        final e = ear = FakeEar();
        final s = newStore(lang: lang, girl: lang == 'ar', name: lang == 'ar' ? 'سلمى' : 'Salma');
        final mic = find.bySemanticsLabel(lang == 'ar' ? 'اسمع تلاوتي' : 'Hear me recite');
        Recital.forget();
        await open(t, s, ReciteScreen(surah: ikhlas), size: size);
        await picture(t, 'recite-1-$name-$lang');
        // the parents' code, then what the microphone does, then the phone's own question
        await t.tap(mic);
        await t.pump(const Duration(seconds: 1));
        for (final d in '1234'.split('')) {
          await t.tap(find.text(s.isAr ? s.num(int.parse(d)) : d).last);
          await t.pump(const Duration(milliseconds: 100));
        }
        await t.pump(const Duration(seconds: 1));
        expect(e.opened, 0);
        await picture(t, 'recite-2-$name-$lang');
        await t.ensureVisible(find.text(lang == 'ar' ? 'أوافق' : 'I agree'));
        await t.tap(find.text(lang == 'ar' ? 'أوافق' : 'I agree'));
        await t.pump(const Duration(seconds: 1));
        expect(s.mic, isTrue);
        expect(e.opened, 1);
        e.say!('قل هو الله احد الله');
        await t.pump(const Duration(milliseconds: 400));
        await picture(t, 'recite-3-$name-$lang');
        e.say!('قل هو الله احد الله لم يلد ولم يولد ولم يكن له كفوا احد');
        await t.tap(find.text(lang == 'ar' ? 'انتهيت' : 'I finished'));
        await t.pump(const Duration(seconds: 2));
        await t.pump(const Duration(seconds: 1));
        await picture(t, 'recite-4-$name-$lang');
        await t.tap(find.text(lang == 'ar' ? 'أعيدي المحاولة' : 'Try again'));
        await t.pump(const Duration(milliseconds: 300));
        e.say!('قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد');
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
        expect(find.byType(Confetti), findsOneWidget);
        await picture(t, 'recite-5-$name-$lang');
        expect(t.takeException(), isNull);
        await close(t);
      });
    }
  }

  testWidgets('a parent says no: nothing is asked of the phone and the lesson goes on', (t) async {
    final e = ear = FakeEar();
    final s = newStore();
    await open(t, s, LessonScreen(surah: ikhlas));
    await t.tap(find.bySemanticsLabel('خيارات'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.bySemanticsLabel('اسمع تلاوتي'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(ReciteScreen), findsOneWidget);
    s.pin = null; // so that the code is not asked for here
    await t.pump();
    await t.tap(find.bySemanticsLabel('اسمع تلاوتي').last);
    await t.pump(const Duration(seconds: 1));
    await t.ensureVisible(find.text('ليس الآن'));
    await t.tap(find.text('ليس الآن'));
    await t.pump(const Duration(seconds: 1));
    expect(s.mic, isFalse);
    expect(e.opened, 0);
    await t.tap(find.bySemanticsLabel('رجوع').last);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    final l = (t.state(find.byType(LessonScreen)) as dynamic).lesson;
    expect(l.paused, isFalse);
    await close(t);
  });

  testWidgets('the parents can take the microphone back', (t) async {
    final s = newStore()..mic = true;
    await open(t, s, const ParentsScreen(tab: ParentsScreen.count - 3));
    await picture(t, 'recite-6-parents');
    await t.tap(find.text('نسمح بالميكروفون لفحص التلاوة'));
    await t.pump();
    expect(s.mic, isFalse);
    await close(t);
  });
}
