import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/art.dart';
import 'package:rabee/core/play.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/games.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/widgets/fit.dart';
import 'package:rabee/widgets/kid.dart';

import 'helpers.dart';

void main() {
  final content = readContent();

  test('every question has one right answer among its choices, at every age', () {
    final r = Random(3);
    for (var level = 0; level < 3; level++) {
      for (var i = 0; i < 400; i++) {
        final o = oddOne(level, r);
        expect(o.items.where((x) => x == o.items[o.answer]).length, 1);
        final n = howMany(level, r);
        expect((n.options.toSet().length, n.options.contains(n.answer), n.answer > 0, n.answer <= 12), (3, true, true, true));
        final w = whatNext(level, r), u = w.shown.toSet().length;
        expect(w.answer, w.shown[w.shown.length % u]);
        expect((w.options.toSet().length, w.options.contains(w.answer)), (w.options.length, true));
        final l = letterAsk(level, r, 28, not: 3);
        expect((l.answer != 3, l.options.toSet().length, l.options.contains(l.answer)), (true, level == 2 ? 4 : 3, true));
        final z = QuizAsk.make(level, r, 28);
        expect((z.options.toSet().length, z.options.contains(z.answer)), (3, true));
        for (var s = 0; s < 8; s++) {
          final c = wuduChoices(level, s, r);
          expect((c.toSet().length, c.contains(s)), (level + 2, true));
        }
        final cone = coneOrder(level, r);
        expect((cone.first, cone.last, cone.toSet().length), ('g/cone', 'g/cherry', cone.length));
        expect(juiceOrder(level, r).values.every((v) => v > 0 && v <= 5), true);
      }
    }
  });

  test('the words that the games say are recorded', () {
    bool said(String l) => content.sara.containsKey(l) || content.teacher.containsKey(l);
    final names = content.sara.keys.toList().sublist(39, 67);
    expect((names.first, names.last, names.length), ('ألف', 'ياء', arabicLetters.length));
    for (final n in names) {
      expect(said('أين حرف $n'), true, reason: n);
    }
    for (var i = 0; i < 26; i++) {
      expect(said('أين الحرف الإنجليزي ${String.fromCharCode(65 + i)}'), true);
    }
    for (final l in [for (final n in digitNames) 'أين الرقم $n', for (final c in quizColors) 'أين اللون ${c.$2}', for (final s in quizShapes) 'أين شكل ${s.$1}']) {
      expect(said(l), true, reason: l);
    }
    for (final s in wuduSteps) {
      expect(said(s.$3), true, reason: s.$3);
    }
    for (final l in [
      'عد الأشكال، ثم اختر الرقم الصحيح',
      'اثنا عشر',
      'ثمانية',
      'حضر طلب القطة',
      'عد واخلط وقدم',
      'رتب خطوات الوضوء',
      'هل نلعب مرة أخرى',
      'ما الشكل الذي يكمل النمط',
    ]) {
      expect(said(l), true, reason: l);
    }
  });

  test('remembering the order: one more each time, and a wrong touch starts it again', () {
    final g = OrderGame(0, Random(1));
    while (!g.over) {
      final wrong = (g.order[0] + 1) % 4;
      expect(g.touch(wrong), false);
      for (final i in g.order) {
        expect(g.finished, false);
        expect(g.touch(i), true);
      }
      if (!g.over) g.more();
    }
    expect(g.order.length, 4);
  });

  test('colour fills one part only, and undo gives back what was there', () {
    // a 20 x 10 picture with a wall down the middle that has no gap
    final lines = Uint8List(20 * 10 * 4);
    for (var y = 0; y < 10; y++) {
      lines[(y * 20 + 10) * 4 + 3] = 255;
    }
    final c = Coloring(20, 10, lines);
    int a(int x, int y) => c.rgba[(y * 20 + x) * 4 + 3];
    expect(c.fill(2, 2, 0xFFFF0000), 0);
    expect((a(0, 9), a(9, 0), a(11, 5), a(19, 9)), (255, 255, 0, 0));
    expect(c.fill(3, 3, 0xFFFF0000), null);
    final was = c.fill(3, 3, 0xFF00FF00);
    expect(was, 0xFFFF0000);
    c.fill(3, 3, was!);
    expect((c.rgba[0], c.rgba[1]), (255, 0));
    c.fill(3, 3, 0);
    expect(a(3, 3), 0);
  });

  /// A child who touches everything still reaches the happy end, and can play again.
  for (final age in [4, 9]) {
    for (final g in gameList.where((g) => g.$1 != 'pray')) {
      testWidgets('${g.$1} can be played to the end at $age', (t) async {
        gameRandom = () => Random(11);
        t.view.physicalSize = const Size(780, 1688);
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final s = newStore()..setChild(age: age);
        await t.pumpWidget(
          RabeeApp(
            store: s,
            content: content,
            sound: SilentSound(length: const Duration(milliseconds: 200)),
            home: g.$5(),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        final hand = Random(5);
        for (var i = 0; i < 1500 && find.byType(WinView).evaluate().isEmpty; i++) {
          final order = find.byType(OrderScreen);
          if (order.evaluate().isNotEmpty) {
            final o = t.state<OrderState>(order);
            if (!o.wait) await t.tapAt(t.getCenter(find.bySemanticsLabel(s.num(o.g.order[o.g.at] + 1)).first));
            await t.pump(const Duration(milliseconds: 300));
            continue;
          }
          for (var k = 0; k < 3 && hand.nextInt(4) == 0; k++) {
            final lane = find.byKey(ValueKey('lane${hand.nextInt(3)}'));
            if (lane.evaluate().isNotEmpty) await t.tapAt(t.getBottomLeft(lane) + const Offset(20, -20));
          }
          final choices = find.descendant(of: find.byType(IgnorePointer), matching: find.byType(Press)).evaluate().toList();
          if (choices.isNotEmpty) await t.tapAt(t.getCenter(find.byWidget(choices[hand.nextInt(choices.length)].widget)));
          await t.pump(const Duration(milliseconds: 250));
        }
        expect(find.byType(WinView), findsOneWidget);
        await t.pump(const Duration(seconds: 1));
        await t.tap(find.text('نلعب مرة أخرى'));
        await t.pump(const Duration(seconds: 1));
        expect(find.byType(WinView), findsNothing);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(minutes: 1));
      });
    }
  }
}
