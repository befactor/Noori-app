import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabee/core/sheets.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/printables.dart';

import 'package:rabee/widgets/pin.dart';

import 'helpers.dart';

void main() {
  test('every page to print has its picture, and together they are small', () {
    final n = {for (final e in sheetPages.entries) e.key: e.value.length, for (final e in sheetLetters.entries) e.key: e.value.length};
    expect(n.keys.toSet(), {'pc', 'pl', 'pf', 'pg', 'fa', 'mt', 'tl', 'pt', 'ar', 'en', 'num'});
    expect(n.values.every((x) => x > 3), true);
    var size = 0;
    for (final e in n.entries) {
      for (var i = 0; i < e.value; i++) {
        size += File('assets/sheets/${e.key}$i.webp').lengthSync();
      }
    }
    expect(size, lessThan(6e6));
  });

  testWidgets('printing asks for the parents\' code, then prints the page as one A4 picture', (t) async {
    final sent = <(Uint8List, String)>[];
    printPage = (png, name) async {
      sent.add((png, name));
      return true;
    };
    Future<void> show(Widget w) async {
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(RabeeApp(store: newStore(), content: readContent(), sound: SilentSound(), home: w));
      await t.pump(const Duration(seconds: 1));
    }

    await show(const PrintablesScreen());
    await t.tap(find.bySemanticsLabel('جداول'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(find.bySemanticsLabel('جدول صيام رمضان'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('30'), findsOneWidget);
    await t.tap(find.text('اطبع'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(sent, isEmpty);
    for (final k in '1234'.split('')) {
      await t.tap(find.descendant(of: find.byType(PinPad), matching: find.text(k)));
      await t.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 20 && sent.isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(sent.single.$2, 'ربيع - جدول صيام رمضان');
    final b = ByteData.sublistView(sent.single.$1);
    expect((b.getUint32(16), b.getUint32(20)), (1260, 1782));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 3));
  });
}
