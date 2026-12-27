import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';

import 'helpers.dart';

/// Pictures of screens while working on them: flutter test <file> --dart-define=SHOTS=folder
const shots = String.fromEnvironment('SHOTS', defaultValue: '/tmp/look');
final content = readContent();
Future<void> fonts() async {
  for (final (family, files) in [
    ('Baloo', ['BalooBhaijaan2-600', 'BalooBhaijaan2-800']),
    ('Readex', ['ReadexPro-400', 'ReadexPro-600']),
    ('RabeeQuran', ['RabeeQuran']),
  ]) {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync())));
    }
    await l.load();
  }
}

Future<void> picture(WidgetTester t, String name) async {
  for (var i = 0; i < 3; i++) {
    await t.runAsync(() async {
      for (final e in find.byType(Image, skipOffstage: false).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
      for (final e in find.byType(DecoratedBox, skipOffstage: false).evaluate()) {
        final d = (e.widget as DecoratedBox).decoration;
        if (d is BoxDecoration && d.image != null) await precacheImage(d.image!.image, e);
      }
    });
    await t.pump(const Duration(milliseconds: 40));
  }
  final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await t.runAsync(() async {
    final im = await layer.toImage(pixelRatio: 1.2);
    final b = await im.toByteData(format: ui.ImageByteFormat.png);
    File('$shots/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(b!.buffer.asUint8List());
  });
}

Future<void> open(WidgetTester t, AppStore store, Widget screen, {Size size = const Size(390, 844), SilentSound? sound}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('shot'),
      child: RabeeApp(store: store, content: content, sound: sound ?? SilentSound(), home: screen),
    ),
  );
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(minutes: 3));
}
