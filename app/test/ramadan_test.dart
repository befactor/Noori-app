import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/ramadan.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/screens/salah.dart';
import 'package:rabee/widgets/fit.dart';
import 'package:rabee/widgets/kid.dart';

import 'helpers.dart';

void main() {
  test('days left, days of the month and Eid', () {
    (Season, int, int) at(String d, {int first = 0, int length = 0}) {
      final r = Ramadan.of(d, moved: (_, w) => w == 's' ? first : length);
      return (r.season, r.n, r.left);
    }

    expect(at('2026-12-27'), (Season.before, 0, 43));
    expect(at('2027-02-08'), (Season.fasting, 1, 29));
    expect(at('2027-03-08'), (Season.fasting, 29, 1));
    expect(at('2027-03-09'), (Season.eid, 1, 0));
    expect(at('2027-03-09', length: 1), (Season.fasting, 30, 1));
    expect(at('2027-02-08', first: 1), (Season.before, 0, 1));
    expect(at('2027-03-12').$1, Season.before);
    expect(at('2040-01-01').$1, Season.unknown);
    expect(Ramadan.of('2027-02-20').day(28), '2027-03-08');
  });

  test('fasting, routine and a moved month are kept; Fajr counts as prayed', () {
    final kv = MemoryKv(),
        s = AppStore(kv, now: () => DateTime(2027, 2, 10))
          ..setFasted('2027-02-09', 2)
          ..setRm('fajr', true)
          ..moveRamadan('2027-02-08', first: 9);
    final again = AppStore(kv, now: () => DateTime(2027, 2, 10));
    expect((again.fasted('2027-02-09'), again.fasted('2027-02-10'), again.rmDone('fajr'), again.prayed(0)), (2, 0, true, true));
    expect((again.ramadanMoved('2027-02-08'), again.ramadan.n), (2, 1));
    expect(s.rmDone('suh'), false);
  });

  test('the whole prayer has all its rakahs', () {
    final c = readContent();
    for (final e in c.prayers.entries) {
      expect(e.value.where((x) => x.pose == 3).length, e.key);
      expect(e.value.where((x) => x.pose == 5).length, e.key * 2);
      expect(e.value.last.pose, 8);
    }
    expect((c.prayer.length, c.ramadanDays.length, c.eid.length), (9, 30, 7));
  });

  for (final words in [false, true]) {
    testWidgets('the prayer game (words: $words) reaches its end', (t) async {
      gameRandom = () => Random(4);
      final s = newStore();
      await t.pumpWidget(
        RabeeApp(
          store: s,
          content: readContent(),
          sound: SilentSound(length: const Duration(milliseconds: 200)),
          home: PrayOrderScreen(words: words),
        ),
      );
      final hand = Random(5);
      for (var i = 0; i < 300 && find.byType(WinView).evaluate().isEmpty; i++) {
        final l = find.descendant(of: find.byType(IgnorePointer), matching: find.byType(Press)).evaluate().toList();
        if (l.isNotEmpty) await t.tapAt(t.getCenter(find.byWidget(l[hand.nextInt(l.length)].widget)));
        await t.pump(const Duration(milliseconds: 600));
      }
      expect(find.byType(WinView), findsOneWidget);
      expect(s.knowsPrayer, true);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }
}
