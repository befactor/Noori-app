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
import 'package:rabee/screens/sports.dart';
import 'package:rabee/widgets/fit.dart';
import 'package:rabee/widgets/kid.dart';

import 'helpers.dart';

void main() {
  final content = readContent();

  test('every question has one right answer among its choices, at every age', () {
    final r = Random(3);
    for (var level = 0; level < 10; level++) {
      for (var i = 0; i < 150; i++) {
        final o = oddOne(level, r);
        expect(o.items.where((x) => x == o.items[o.answer]).length, 1);
        final n = howMany(level, r);
        expect((n.options.toSet().length, n.options.contains(n.answer), n.answer > 0, n.answer <= 12), (3, true, true, true));
        final w = whatNext(level, r), u = w.shown.toSet().length;
        expect(w.answer, w.shown[w.shown.length % u]);
        expect((w.options.toSet().length, w.options.contains(w.answer)), (w.options.length, true));
        for (final (k, x) in topics.indexed) {
          final z = QuizAsk.make(level, r, topic: x.$1, choices: 3 + i % 2);
          expect((z.options.toSet().length, z.options.contains(z.answer), k == 5 || z.kind.index == k), (3 + i % 2, true, true));
        }
        for (var s = 0; s < 8; s++) {
          final c = wuduChoices(level, s, r);
          expect((c.toSet().length, c.contains(s)), (rule('wudu', level) + 1, true));
        }
        final cone = coneOrder(level, r);
        expect((cone.first, cone.last, cone.toSet().length), ('g/cone', 'g/cherry', cone.length));
        final juice = juiceOrder(level, r);
        expect((juice.length, juice.values.first), (rule('juiK', level), rule('juiR', level)));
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
    for (final l in [
      for (final n in digitNames) 'أين الرقم $n',
      for (final c in quizColors) 'أين اللون ${c.$2}',
      for (final s in quizShapes) 'أين شكل ${s.$1}',
    ]) {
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
    expect(g.order.length, 3);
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

  test('the levels are kept for each child under the names of the web app', () {
    final s = newStore();
    expect((s.levelsOpen('pairs'), s.levelStars('pairs', 0)), (1, 0));
    s.levelDone('pairs', 0, 2);
    s.levelDone('pairs', 0, 1);
    expect((s.levelsOpen('pairs'), s.levelStars('pairs', 0), s.gameStars('pairs')), (2, 2, 2));
    s.levelDone('pairs', 9, 3);
    expect(s.levelsOpen('pairs'), 10);
    s.addChild();
    expect(s.levelsOpen('pairs'), 1);
  });

  testWidgets('from the games: what to learn, the map, a game, its stars and the next level', (t) async {
    gameRandom = () => Random(2);
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final s = newStore()..openToday(true);
    await t.pumpWidget(
      RabeeApp(
        store: s,
        content: content,
        sound: SilentSound(length: const Duration(milliseconds: 100)),
        home: const GamesScreen(),
      ),
    );
    Future<void> settle() async {
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 700));
    }

    await settle();
    await t.tap(find.bySemanticsLabel('أتعلم'));
    await settle();
    await t.tap(find.bySemanticsLabel('الأرقام'));
    await settle();
    // the number on the picture opens the map of all levels
    await t.tap(find.byKey(const ValueKey('levels-football')));
    await settle();
    expect(s.topic, 'num');
    // a closed level does not open
    await t.tap(find.byKey(const ValueKey('level4')));
    await settle();
    expect(find.byType(FootballScreen), findsNothing);
    await t.tap(find.byKey(const ValueKey('level0')));
    await settle();
    for (var i = 0; i < 40 && find.byType(WinView).evaluate().isEmpty; i++) {
      expect(find.textContaining('أين الرقم'), findsOneWidget);
      final signs = find.byType(Sign).evaluate().toList();
      await t.tapAt(t.getCenter(find.byWidget(signs[i % signs.length].widget)));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 2));
    }
    await settle();
    expect(s.levelsOpen('afoot'), 2);
    expect(s.levelStars('afoot', 0), greaterThan(0));
    await t.tap(find.text('المرحلة التالية'));
    await settle();
    expect(find.text('كرة القدم'), findsNothing);
    expect(find.textContaining('· 2'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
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
        for (var i = 0; i < 4000 && find.byType(WinView).evaluate().isEmpty; i++) {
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
