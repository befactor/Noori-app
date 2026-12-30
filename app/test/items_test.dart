import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/clothes.dart';
import 'package:rabee/core/play.dart';
import 'package:rabee/core/sheets.dart';
import 'package:rabee/screens/adhkar.dart';
import 'package:rabee/screens/home.dart';
import 'package:rabee/screens/parents.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/screens/printables.dart';
import 'package:rabee/screens/setup.dart';
import 'package:rabee/screens/shops.dart';
import 'package:rabee/screens/sports.dart';
import 'package:rabee/widgets/doll.dart';
import 'package:rabee/widgets/gear.dart';
import 'package:rabee/widgets/pin.dart';

import 'helpers.dart';
import 'look.dart';
import 'screens_test.dart' show fits;

const _sizes = {'small': Size(320, 568), 'low': Size(360, 640), 'phone': Size(390, 844), 'tablet': Size(834, 1112)};

void main() {
  setUpAll(fonts);
  Future<void> go(WidgetTester t, [int ms = 600]) async {
    await t.pump();
    await t.pump(Duration(milliseconds: ms));
  }

  for (final MapEntry(key: size, value: z) in _sizes.entries) {
    testWidgets('$size: the settings, the code and going without one, the age', (t) async {
      final s = newStore(), en = newStore(lang: 'en');
      await open(t, s, HomeScreen(onNewChild: () {}), size: z);
      expect(find.byType(SettingsButton), findsOneWidget);
      fits(t);
      await picture(t, 'home-$size');
      await t.tap(find.text('الإعدادات'));
      await go(t);
      expect(find.byType(PinPad), findsOneWidget);
      await close(t);
      await open(t, s, ParentsScreen(key: UniqueKey()), size: z);
      expect(find.text('الإعدادات'), findsOneWidget);
      fits(t);
      await picture(t, 'settings-$size');
      await open(t, s, ParentsScreen(key: UniqueKey(), tab: 12), size: z);
      fits(t);
      await picture(t, 'pin-$size');
      await t.tap(find.text('بلا رمز'));
      await go(t);
      expect((s.pin, s.asksPin, find.byType(PinPad).evaluate().length), ('off', false, 0));
      await picture(t, 'pin-off-$size');
      // nothing asks for it now
      await open(
        t,
        s,
        HomeScreen(key: UniqueKey(), onNewChild: () {}),
        size: z,
      );
      await t.tap(find.text('الإعدادات'));
      await go(t);
      expect((find.byType(PinPad).evaluate().length, find.byType(ParentsScreen).evaluate().length), (0, 1));
      // and it can be turned on again
      await close(t);
      await open(t, s, ParentsScreen(key: UniqueKey(), tab: 12), size: z);
      await t.tap(find.text('برمز سري'));
      await go(t);
      expect(s.asksPin, false);
      for (final k in '56785678'.split('')) {
        await t.tap(find.descendant(of: find.byType(PinPad), matching: find.text(k)));
        await t.pump(const Duration(milliseconds: 60));
      }
      expect((s.pin, s.asksPin), ('5678', true));

      await open(t, s, ParentsScreen(key: UniqueKey(), tab: 9), size: z);
      fits(t);
      await picture(t, 'children-$size');
      await t.tap(find.text('9'));
      await t.pump();
      expect(s.age, 9);
      await open(
        t,
        en,
        SetupScreen(key: UniqueKey(), onDone: () {}),
        size: z,
      );
      await t.tap(find.text('Other'));
      await go(t);
      fits(t);
      await t.enterText(find.byKey(const ValueKey('age')), '٤٤');
      await t.pump();
      await picture(t, 'age-other-$size');
      expect(en.age, 6);
      await t.enterText(find.byKey(const ValueKey('age')), '2');
      await t.pump();
      expect(en.age, 2);
      s.pin = null;
      await open(
        t,
        s,
        SetupScreen(key: UniqueKey(), step: 1, onDone: () {}),
        size: z,
      );
      fits(t);
      await picture(t, 'setup-pin-$size');
      await t.tap(find.text('المتابعة بلا رمز'));
      await go(t);
      expect(s.pin, 'off');
      expect(find.text('المتابعة بلا رمز'), findsNothing);
      await close(t);
    });

    testWidgets('$size: juice and ice cream are given with a button, order after order', (t) async {
      gameRandom = () => Random(3);
      addTearDown(() => gameRandom = Random.new);
      final s = newStore();
      await open(t, s, const JuiceScreen(), size: z);
      for (var round = 0; round < 3; round++) {
        // touch every fruit until the glass is full
        for (var i = 0; i < 40 && find.text('اخلط العصير').evaluate().isEmpty; i++) {
          final f = find.byType(PicTile);
          await t.tap(f.at(i % f.evaluate().length));
          await t.pump(const Duration(milliseconds: 60));
        }
        await t.tap(find.text('اخلط العصير'));
        await t.pump(const Duration(milliseconds: 1600));
        await go(t);
        // it waits for the child
        await t.pump(const Duration(seconds: 6));
        expect(find.text('قدم العصير'), findsOneWidget);
        if (round == 0) await picture(t, 'juice-give-$size');
        await t.tap(find.text('قدم العصير'));
        await go(t);
        if (round == 0) await picture(t, 'juice-given-$size');
        expect(find.text('قدم العصير'), findsNothing);
        await t.pump(const Duration(milliseconds: 1300));
        await go(t, 100);
      }
      expect(find.text('نلعب مرة أخرى'), findsOneWidget);
      await open(t, s, IceScreen(key: UniqueKey()), size: z);
      for (var round = 0; round < 3; round++) {
        for (var i = 0; i < 60 && find.text('قدم الطلب').evaluate().isEmpty; i++) {
          final f = find.byType(PicTile);
          await t.tap(f.at(i % f.evaluate().length));
          await t.pump(const Duration(milliseconds: 60));
        }
        await go(t);
        expect(find.text('قدم الطلب'), findsOneWidget);
        if (round == 1) await picture(t, 'ice-give-$size');
        await t.tap(find.text('قدم الطلب'));
        await t.pump(const Duration(milliseconds: 1800));
        await go(t, 100);
      }
      expect(find.text('نلعب مرة أخرى'), findsOneWidget);
      await close(t);
    });

    testWidgets('$size: a letter with its picture, its word, listen and next; the new pages', (t) async {
      final s = newStore(), en = newStore(lang: 'en');
      for (final (name, st, w) in [
        ('all', s, const PrintablesScreen()),
        ('letters', s, const PrintablesScreen(kind: 'ar')),
        ('ar', s, const PrintablesScreen(kind: 'ar', page: 4)),
        ('en', en, const PrintablesScreen(kind: 'en', page: 0)),
        ('en-n', en, const PrintablesScreen(kind: 'en', page: 13)),
        ('num', s, const PrintablesScreen(kind: 'num', page: 7)),
        ('fa', s, const PrintablesScreen(kind: 'fa', page: 0)),
        ('mt', s, const PrintablesScreen(kind: 'mt')),
        ('mt0', s, const PrintablesScreen(kind: 'mt', page: 0)),
        ('tl', en, const PrintablesScreen(kind: 'tl', page: 7)),
        ('pt', s, const PrintablesScreen(kind: 'pt')),
      ]) {
        await open(
          t,
          st,
          KeyedSubtree(key: UniqueKey(), child: w),
          size: z,
        );
        for (var i = 0; i < 6; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pump(const Duration(milliseconds: 40));
        }
        fits(t);
        await picture(t, 'print-$name-$size');
      }
      await open(
        t,
        s,
        PrintablesScreen(key: UniqueKey(), kind: 'ar', page: 27),
        size: z,
      );
      expect((find.text('يد').evaluate().length, find.text('اسمع').evaluate().length), (1, 1));
      await t.tap(find.text('التالي'));
      await go(t);
      expect(find.text('أرنب'), findsOneWidget);
      await close(t);
    });
  }

  testWidgets('a balloon has the colour that is asked for', (t) async {
    addTearDown(() => gameRandom = Random.new);
    for (final (i, seed) in const [1, 2, 3, 4].indexed) {
      gameRandom = () => Random(seed);
      final s = newStore()..topic = 'col';
      await open(t, s, Level.of('balloons', 9, () => BalloonsScreen(key: UniqueKey())));
      await t.pump(const Duration(milliseconds: 1800));
      expect(find.byType(Sign), findsNothing);
      await picture(t, 'balloons-$i');
    }
    await t.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: const Color(0xFFBFE6FF),
            child: Row(
              children: [
                for (var i = 0; i < quizColors.length; i++)
                  Expanded(
                    child: ColorFiltered(colorFilter: balloonColor(balloonTint(i)), child: Image.asset('assets/web/img/g/balloon.webp')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await picture(t, 'balloon-colours');
    await close(t);
  });

  testWidgets('the sunnahs of Friday are shown on Friday only', (t) async {
    await open(t, newStore(), const AdhkarScreen());
    await t.tap(find.bySemanticsLabel('خيارات'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('سنن الجمعة'), findsNothing);
    await t.tap(find.bySemanticsLabel('إغلاق'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await open(t, newStore(now: () => DateTime(2027, 1, 8, 10)), AdhkarScreen(key: UniqueKey()));
    await t.tap(find.bySemanticsLabel('خيارات'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('سنن الجمعة'), findsOneWidget);
    await close(t);
  });

  test('a picture and a word for the letters', () {
    final c = readContent();
    for (final k in ['ar', 'en']) {
      expect(c.letters[k]!.length, sheetLetters[k]!.length);
    }
    expect(c.letters['ar']!.every((x) => x.$1.isNotEmpty && x.$2.isNotEmpty), isTrue);
  });

  testWidgets('every top with every trousers and skirt', (t) async {
    Future<void> grid(String name, bool boy, List<Map<String, String>> l, int cols) async {
      t.view.physicalSize = const Size(1500, 1900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('shot'),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ColoredBox(
              color: const Color(0xFFFF00FF),
              child: GridView.count(
                crossAxisCount: cols,
                childAspectRatio: 1.05,
                children: [
                  for (final o in l)
                    ClipRect(
                      child: LayoutBuilder(
                        // only the waist
                        builder: (_, c) => Stack(
                          children: [
                            Positioned(
                              left: -c.maxWidth * .5,
                              top: -c.maxWidth * 1.35,
                              width: c.maxWidth * 2,
                              height: c.maxWidth * 3,
                              child: Doll(o, boy: boy),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await picture(t, name);
    }

    await grid('dolls-boy', true, [
      for (final a in boyClothes['t']!.keys)
        if (a != 2)
          for (final b in boyClothes['b']!.keys) {'t': '$a', 'b': '$b'},
    ], 7);
    await grid('dolls-girl', false, [
      for (var a = 1; a <= 10; a++)
        for (var b = 1; b <= 10; b++) {'b': '$a', 'k': '$b'},
    ], 10);
    await close(t);
  });
}
