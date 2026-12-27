import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/sheets.dart';
import 'package:rabee/screens/printables.dart';
import 'package:rabee/screens/write.dart';

import 'helpers.dart';
import 'look.dart';
import 'screens_test.dart' show fits;

/// Letters and numbers are written with a finger on the screen, and checked as in the web app.
void main() {
  setUpAll(fonts);

  Future<void> wait(WidgetTester t, bool Function() ok) async {
    for (var i = 0; i < 60 && !ok(); i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  test('each letter and number has its spoken name, and all of them are recorded', () {
    final c = readContent();
    for (final e in sheetNames.entries) {
      expect(e.value.length, sheetLetters[e.key]!.length);
      expect(e.value.where((x) => !c.sara.containsKey(x)), isEmpty);
    }
    expect(c.sara.containsKey('اكتب بإصبعك أولا'), isTrue);
  });

  testWidgets('every letter fits the board; written well it is right, half written or scribbled it is not', (t) async {
    await t.runAsync(() async {
      for (final e in sheetLetters.entries) {
        for (final ch in e.value.split('')) {
          final l = await BigLetter.of(e.key == 'en' ? '$ch ${ch.toLowerCase()}' : ch), on = await inkOf(l);
          expect(on.length, greaterThan(60), reason: ch);
          for (final p in on) {
            expect(p.dx > 60 && p.dx < 540 && p.dy > 60 && p.dy < 540, isTrue, reason: '$ch $p');
          }
          final (done, out) = await gradeWriting(l, [
            for (final p in on) [p],
          ]);
          expect(done >= 72 && out <= 28, isTrue, reason: '$ch $done $out');
          final (some, _) = await gradeWriting(l, [
            [on.first],
          ]);
          expect(some, lessThan(72), reason: ch);
          final (_, wild) = await gradeWriting(l, [
            for (var y = 20.0; y < 600; y += 35) [Offset(10, y), Offset(590, y)],
          ]);
          expect(wild, greaterThan(28), reason: ch);
          l.dispose();
        }
      }
    });
  });

  for (final (name, size) in const [('small', Size(320, 568)), ('phone', Size(390, 844)), ('wide', Size(1112, 834)), ('tablet', Size(834, 1112))]) {
    testWidgets('$name: the child writes, clears, is corrected, writes well and goes on', (t) async {
      final s = newStore()..pin = null;
      await open(t, s, const PrintablesScreen(kind: 'ar', page: 1), size: size);
      final board = find.byKey(const ValueKey('write'));
      for (var i = 0; i < 12; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 50));
      }
      fits(t);
      await t.tap(find.text('صحح'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('اكتب بإصبعك أولا'), findsOneWidget);
      final box = t.getRect(board);
      Offset at(Offset p) => box.topLeft + p * (box.width / 600);

      // free ink: also far from the letter
      final g = await t.startGesture(at(const Offset(60, 60)));
      await g.moveTo(at(const Offset(540, 80)));
      await g.moveTo(at(const Offset(300, 330)));
      await g.up();
      await t.pump(const Duration(milliseconds: 200));
      await picture(t, 'write-$name-1-ink');
      await t.tap(find.text('صحح'));
      await wait(t, () => find.textContaining('الأحمر').evaluate().isNotEmpty);
      expect(find.textContaining('الأحمر'), findsOneWidget);
      fits(t);
      await picture(t, 'write-$name-2-wrong');
      await t.tap(find.bySemanticsLabel('امسح'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('الأحمر'), findsNothing);

      late List<Offset> on;
      await t.runAsync(() async => on = await inkOf(await BigLetter.of('ب')));
      for (final p in on) {
        await t.tapAt(at(p));
      }
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.text('صحح'));
      await wait(t, () => find.textContaining('كتابة صحيحة').evaluate().isNotEmpty);
      expect(find.textContaining('كتابة صحيحة'), findsOneWidget);
      await picture(t, 'write-$name-3-right');

      // the paper is still there for the parent
      (Uint8List, String)? sent;
      final was = printPage;
      addTearDown(() => printPage = was);
      printPage = (png, title) async {
        sent = (png, title);
        return true;
      };
      await t.pump(const Duration(seconds: 4));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('ت'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('اطبع'));
      await wait(t, () => sent != null);
      expect(sent!.$2, 'ربيع - ت');
      final b = ByteData.sublistView(sent!.$1);
      expect((b.getUint32(16), b.getUint32(20)), (1260, 1782));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 3));
    });
  }
}
