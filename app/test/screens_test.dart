import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/race.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/home.dart';
import 'package:rabee/screens/lesson.dart';
import 'package:rabee/screens/map.dart';
import 'package:rabee/screens/parents.dart';
import 'package:rabee/screens/race.dart';
import 'package:rabee/screens/setup.dart';
import 'package:rabee/screens/start.dart';
import 'package:rabee/widgets/pin.dart';

import 'helpers.dart';

/// Opens every screen on several phone sizes in both languages. Any overflow fails the test.
/// With --dart-define=SHOTS=folder it also writes a picture of each screen.
const shots = String.fromEnvironment('SHOTS');
const sizes = {'small': Size(320, 568), 'phone': Size(390, 844), 'tablet': Size(834, 1112)};

void main() {
  final content = readContent();

  setUpAll(() async {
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
    final icons = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  });

  Future<void> picture(WidgetTester t, String name) async {
    // decode the pictures of this screen before looking at it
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
    if (shots.isEmpty) return;
    final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
    await t.runAsync(() async {
      final im = await layer.toImage(pixelRatio: 2);
      final b = await im.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(b!.buffer.asUint8List());
    });
  }

  Future<void> open(WidgetTester t, Size size, AppStore store, Widget screen, {SilentSound? sound}) async {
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

  AppStore busy({String lang = 'ar', bool girl = false}) {
    final s = newStore(lang: lang, girl: girl, name: girl ? 'مريم' : 'سالم');
    for (final id in [1, 114, 113]) {
      s.finishSurah(id);
    }
    s
      ..raceWon(1)
      ..raceWon(114)
      ..keepPlace(112, heard: true, ayah: 1);
    return s;
  }

  for (final MapEntry(key: sizeName, value: size) in sizes.entries) {
    for (final lang in ['ar', 'en']) {
      String n(String x) => '$sizeName-$lang-$x';
      group('$sizeName $lang', () {
        testWidgets('start', (t) async {
          await open(t, size, newStore(lang: lang), StartScreen(onDone: () {}));
          await t.pump(const Duration(milliseconds: 600));
          await picture(t, n('01-start'));
          await close(t);
        });
        testWidgets('setup', (t) async {
          for (var i = 0; i < 4; i++) {
            await open(t, size, newStore(lang: lang, girl: i == 2, name: i == 2 ? 'مريم' : 'سالم'), SetupScreen(key: ValueKey(i), step: i, onDone: () {}));
            await t.pump(const Duration(seconds: 1));
            await picture(t, n('02-setup$i'));
          }
          await close(t);
        });
        testWidgets('home', (t) async {
          await open(t, size, newStore(lang: lang), HomeScreen(onNewChild: () {}));
          await picture(t, n('03-home-new'));
          await open(t, size, busy(lang: lang, girl: true), HomeScreen(key: UniqueKey(), onNewChild: () {}));
          await picture(t, n('03-home'));
          await close(t);
        });
        testWidgets('map', (t) async {
          await open(t, size, busy(lang: lang), const MapScreen());
          await picture(t, n('04-map'));
          await close(t);
        });
        testWidgets('lesson', (t) async {
          await open(t, size, newStore(lang: lang), LessonScreen(surah: content.surah(112)));
          await t.pump(const Duration(milliseconds: 700));
          await picture(t, n('05-listen'));
          await t.pump(const Duration(seconds: 9));
          for (var i = 0; i < 2; i++) {
            await t.pump(const Duration(seconds: 3));
            await t.pump(const Duration(seconds: 3));
          }
          var g = 0;
          while (find.text(lang == 'ar' ? 'قلتها' : 'I said it').evaluate().isEmpty && g++ < 40) {
            await t.pump(const Duration(milliseconds: 200));
          }
          await t.pump(const Duration(milliseconds: 400));
          await picture(t, n('06-turn'));
          await close(t);
        });
        testWidgets('long ayahs and the end', (t) async {
          final long = content.surah(98);
          final s = newStore(lang: lang)..keepPlace(98, heard: true, ayah: 7);
          await open(t, size, s, LessonScreen(surah: long));
          await t.pump(const Duration(seconds: 1));
          await picture(t, n('07-long'));
          final s2 = newStore(lang: lang)
            ..setChild(look: 3)
            ..keepPlace(108, heard: true, ayah: 2);
          await open(t, size, s2, LessonScreen(key: UniqueKey(), surah: content.surah(108)));
          for (var i = 0; i < 900 && !s2.memorized(108); i++) {
            await t.pump(const Duration(milliseconds: 100));
          }
          expect(s2.memorized(108), true);
          await t.pump(const Duration(milliseconds: 1300));
          await picture(t, n('08-done'));
          await close(t);
        });
        testWidgets('race', (t) async {
          final r = Race(content.surah(112), content.surahs, age: 6, random: Random(5));
          await open(t, size, busy(lang: lang), RaceScreen(surah: content.surah(112), race: r));
          for (var i = 0; i < 6; i++) {
            await t.tap(find.byKey(ValueKey('${r.at}-${r.words[r.at].$1}')));
            await t.pump(const Duration(milliseconds: 100));
          }
          await t.pump(const Duration(seconds: 1));
          await picture(t, n('09-race'));
          while (!r.over) {
            await t.tap(find.byKey(ValueKey('${r.at}-${r.words[r.at].$1}')));
            await t.pump(const Duration(milliseconds: 100));
          }
          await t.pump(const Duration(milliseconds: 1300));
          await picture(t, n('10-race-end'));
          await close(t);
        });
        testWidgets('parents', (t) async {
          await open(t, size, busy(lang: lang), const ParentsScreen());
          await picture(t, n('11-parents'));
          await close(t);
        });
      });
    }
  }

  testWidgets('leaving a lesson needs the parents\' code, also with the phone\'s back button', (t) async {
    final s = newStore();
    await open(t, sizes['phone']!, s, HomeScreen(onNewChild: () {}));
    await t.tap(find.text('هيا نحفظ'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(LessonScreen), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('أدخلوا الرمز السري'), findsOneWidget);
    await picture(t, 'phone-ar-12-code');
    Finder key(String k) => find.descendant(of: find.byType(PinPad), matching: find.text(k));
    for (final k in ['١', '١', '١', '١']) {
      await t.tap(key(k));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('ليس صحيحا، جرب مرة أخرى'), findsOneWidget);
    for (final k in ['١', '٢', '٣', '٤']) {
      await t.tap(key(k));
      await t.pump(const Duration(milliseconds: 400));
    }
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(LessonScreen), findsNothing);
    await close(t);
  });

  testWidgets('first run: dua, setup, home', (t) async {
    final s = AppStore(MemoryKv(), now: () => day1);
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RabeeApp(store: s, content: content, sound: SilentSound()));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(StartScreen), findsOneWidget);
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(SetupScreen), findsOneWidget);
    await t.enterText(find.byType(TextField), 'سالم');
    await t.pump();
    await t.tap(find.text('التالي'));
    await t.pump(const Duration(seconds: 1));
    for (var i = 0; i < 2; i++) {
      for (final k in ['١', '٢', '٣', '٤']) {
        await t.tap(find.text(k).first);
        await t.pump(const Duration(milliseconds: 400));
      }
    }
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('هذا أنا'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('هيا نبدأ'));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect((s.name, s.pin, s.world), ('سالم', '1234', 'noor'));
    await close(t);
  });
}
