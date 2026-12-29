import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/art.dart';
import 'package:rabee/core/content.dart';
import 'package:rabee/core/race.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/adhkar.dart';
import 'package:rabee/screens/after.dart';
import 'package:rabee/screens/day.dart';
import 'package:rabee/screens/draw.dart';
import 'package:rabee/core/app.dart';
import 'package:rabee/core/ramadan.dart';
import 'package:rabee/core/room.dart';
import 'package:rabee/screens/games.dart';
import 'package:rabee/screens/ramadan.dart';
import 'package:rabee/screens/room.dart';
import 'package:rabee/screens/room_boy.dart';
import 'package:rabee/screens/room_play.dart';
import 'package:rabee/screens/salah.dart';
import 'package:rabee/screens/hadith.dart';
import 'package:rabee/screens/home.dart';
import 'package:rabee/core/play.dart';
import 'package:rabee/screens/lesson.dart';
import 'package:rabee/screens/levels.dart';
import 'package:rabee/screens/map.dart';
import 'package:rabee/screens/meanings.dart';
import 'package:rabee/screens/own.dart';
import 'package:rabee/screens/parents.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/screens/printables.dart';
import 'package:rabee/screens/race.dart';
import 'package:rabee/screens/setup.dart';
import 'package:rabee/screens/start.dart';
import 'package:rabee/screens/stickers.dart';
import 'package:rabee/screens/stories.dart';
import 'package:rabee/widgets/fit.dart';
import 'package:rabee/widgets/pin.dart';

import 'helpers.dart';

/// Opens every screen on several phone sizes in both languages. Any overflow fails the test.
/// With --dart-define=SHOTS=folder it also writes a picture of each screen.
const shots = String.fromEnvironment('SHOTS');
const sizes = {'small': Size(320, 568), 'phone': Size(390, 844), 'tablet': Size(834, 1112)};

/// The rule of this app: a screen shows everything at once, nothing is reached by scrolling.
void fits(WidgetTester t) {
  for (final s in t.stateList<ScrollableState>(find.byWidgetPredicate((w) => w is Scrollable))) {
    if (s.context.findAncestorWidgetOfExactType<PageView>() != null && s.context.findAncestorWidgetOfExactType<SingleChildScrollView>() == null) continue;
    if (s.context.findAncestorWidgetOfExactType<TextField>() != null) continue;
    expect(
      s.position.maxScrollExtent,
      lessThan(1),
      reason: 'something on this screen has to be scrolled: ${s.context.findAncestorWidgetOfExactType<FitText>()?.text}',
    );
  }
}

void main() {
  final content = readContent();
  int long(Hadith h) => h.text.length + h.meaning.length + (h.english?.length ?? 0);
  final longest = content.hadithsEn.reduce((a, b) => long(a) > long(b) ? a : b).i;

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
          fits(t);
          await picture(t, n('01-start'));
          await close(t);
        });
        testWidgets('setup', (t) async {
          for (var i = 0; i < 4; i++) {
            await open(t, size, newStore(lang: lang, girl: i == 2, name: i == 2 ? 'مريم' : 'سالم'), SetupScreen(key: ValueKey(i), step: i, onDone: () {}));
            await t.pump(const Duration(seconds: 1));
            fits(t);
            await picture(t, n('02-setup$i'));
          }
          await close(t);
        });
        testWidgets('home', (t) async {
          await open(t, size, newStore(lang: lang), HomeScreen(onNewChild: () {}));
          fits(t);
          await picture(t, n('03-home-new'));
          await open(t, size, busy(lang: lang, girl: true), HomeScreen(key: UniqueKey(), onNewChild: () {}));
          fits(t);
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
          fits(t);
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
          fits(t);
          await picture(t, n('06-turn'));
          await close(t);
        });
        testWidgets('long ayahs and the end', (t) async {
          final long = content.surah(98);
          final s = newStore(lang: lang)..keepPlace(98, heard: true, ayah: 7);
          await open(t, size, s, LessonScreen(surah: long));
          await t.pump(const Duration(seconds: 1));
          fits(t);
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
          fits(t);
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
          fits(t);
          await picture(t, n('09-race'));
          while (!r.over) {
            await t.tap(find.byKey(ValueKey('${r.at}-${r.words[r.at].$1}')));
            await t.pump(const Duration(milliseconds: 100));
          }
          await t.pump(const Duration(milliseconds: 1300));
          fits(t);
          await picture(t, n('10-race-end'));
          await close(t);
        });
        testWidgets('listening race', (t) async {
          final s = busy(lang: lang)..setChild(age: 5), x = content.surah(112);
          s.keepPlace(112, heard: true, ayah: 2);
          await open(t, size, s, ListenRaceScreen(surah: x));
          fits(t);
          for (var i = 0; i < 6; i++) {
            final r = t.state<ListenRaceState>(find.byType(ListenRaceScreen)).race;
            await t.pump(const Duration(seconds: 3));
            if (!r.step.find) {
              if (i == 0) await picture(t, n('11-listen'));
              fits(t);
              final hand = await t.startGesture(t.getCenter(find.bySemanticsLabel(lang == 'ar' ? 'اضغط مطولا وكرر الآية' : 'Hold and repeat the ayah').first));
              await t.pump(const Duration(milliseconds: 600));
              expect(r.at, i);
              await t.pump(const Duration(seconds: 2));
              await hand.up();
            } else {
              for (var k = 0; k < 12; k++) {
                await t.pump(const Duration(seconds: 1));
              }
              fits(t);
              if (i == 1) {
                await picture(t, n('12-lanterns'));
                await t.tap(find.byKey(ValueKey('lamp${(r.options.indexOf(r.step.ayah) + 1) % 3}')));
                expect(r.mistakes, 1);
                for (var k = 0; k < 14; k++) {
                  await t.pump(const Duration(seconds: 1));
                }
              }
              await t.tap(find.byKey(ValueKey('lamp${r.options.indexOf(r.step.ayah)}')));
            }
            expect(r.at, i + 1);
            await t.pump(const Duration(milliseconds: 1100));
          }
          expect(s.stars(112), 2);
          fits(t);
          await t.pump(const Duration(seconds: 1));
          await picture(t, n('13-listen-end'));
          await close(t);
        });
        testWidgets('hadith', (t) async {
          final s = busy(lang: lang);
          await open(t, size, s, HadithScreen(index: lang == 'ar' ? 0 : longest));
          fits(t);
          await picture(t, n('20-hadith'));
          // one that is told by its meaning only
          await open(t, size, s, HadithScreen(key: UniqueKey(), index: 7));
          fits(t);
          expect(find.bySemanticsLabel(lang == 'ar' ? 'توقف' : 'Hear it again').evaluate().length, lang == 'ar' ? 1 : 0);
          await open(t, size, s, HadithScreen(key: UniqueKey(), index: lang == 'ar' ? 0 : longest));
          await t.pump(const Duration(seconds: 5));
          await t.tap(find.text(lang == 'ar' ? 'فهمت' : 'I got it'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('21-hadith-ask'));
          final h = content.hadithsIn(lang == 'ar')[lang == 'ar' ? 0 : longest];
          await t.tap(find.text(h.meaning));
          await t.pump();
          await t.pump(const Duration(seconds: 2));
          expect((s.hadithKnown(h.i), s.stepDone('h')), (true, true));
          await picture(t, n('22-hadith-win'));
          await open(t, size, s, const HadithsScreen());
          fits(t);
          await picture(t, n('23-hadiths'));
          await close(t);
        });
        testWidgets('adhkar', (t) async {
          final s = busy(lang: lang);
          await open(t, size, s, const AdhkarScreen());
          fits(t);
          await picture(t, n('24-adhkar'));
          var said = 0;
          while (!s.stepDone('a') && said++ < 40) {
            await t.tap(find.text(lang == 'ar' ? 'قلتها' : 'I said it'));
            await t.pump(const Duration(milliseconds: 100));
            if (said == 4) await picture(t, n('25-adhkar-3'));
            await t.pump(const Duration(milliseconds: 1200));
            await t.pump(const Duration(milliseconds: 400));
            fits(t);
          }
          expect(s.adhkarDone(content), 5);
          await t.pump(const Duration(seconds: 1));
          await picture(t, n('26-adhkar-win'));
          await close(t);
        });
        testWidgets('stories', (t) async {
          final s = busy(lang: lang, girl: true)..readStory(0);
          await open(t, size, s, const StoriesScreen());
          fits(t);
          await picture(t, n('27-stories'));
          await open(t, size, s, StoriesScreen(key: UniqueKey(), companions: true));
          fits(t);
          await picture(t, n('28-companions'));
          for (final b in [const BookScreen.story(0), const BookScreen.story(10), const BookScreen.companion(1)]) {
            await open(t, size, s, KeyedSubtree(key: UniqueKey(), child: b));
            fits(t);
            await picture(t, n('29-book-${b.companion ? 'c' : b.index}'));
            while (find.bySemanticsLabel(lang == 'ar' ? 'التالي' : 'Next').evaluate().isNotEmpty) {
              await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'التالي' : 'Next'));
              await t.pump();
              await t.pump(const Duration(milliseconds: 500));
              fits(t);
            }
            if (b.companion) await picture(t, n('29-book-last'));
            await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'انتهيت' : 'Finished'));
            await t.pump();
            await t.pump(const Duration(seconds: 1));
          }
          expect((s.storyRead(10), s.companionRead(1)), (true, true));
          await picture(t, n('30-book-win'));
          await close(t);
        });
        testWidgets('day', (t) async {
          final s = busy(lang: lang);
          await open(t, size, s, const DayScreen());
          await picture(t, n('31-day-new'));
          await t.tap(find.text(lang == 'ar' ? 'يوم جاهز' : 'A ready day'));
          await t.pump(const Duration(seconds: 1));
          await t.tap(find.text(lang == 'ar' ? 'أتوضأ' : 'Make wudu'));
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('32-day'));
          expect(s.ticked(1, 'wudu'), true);
          await open(t, size, s, DayScreen(key: UniqueKey(), edit: true, slot: 5));
          fits(t);
          await picture(t, n('33-day-edit'));
          s
            ..setPrayed(0, true)
            ..setPrayed(1, true, s.week[0])
            ..setHabit('d0', true, s.week[1]);
          await open(t, size, s, DayScreen(key: UniqueKey(), slot: 5));
          fits(t);
          await picture(t, n('34-day-night'));
          await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'أسبوعي' : 'My week'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('35-week'));
          final own = s.addOwn('أساعد جدتي في المطبخ', 'p:rt-cook', slot: 2);
          s
            ..plan = [
              ...[
                for (final x in s.plan!) [...x],
              ],
            ]
            ..setHabit(own, true);
          await t.tap(find.text(lang == 'ar' ? 'عاداتي' : 'My habits'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('35-week-habits'));
          await close(t);
        });
        testWidgets('own things, goals and rewards', (t) async {
          final s = busy(lang: lang)..setChild(age: 7);
          await open(t, size, s, const OwnForm(title: 'شيء جديد في يومي', hint: 'ماذا أفعل؟'));
          fits(t);
          await picture(t, n('36-own'));
          await open(t, size, s, const GoalsScreen());
          fits(t);
          await picture(t, n('37-goals'));
          await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'أتكلم بلطف ولا أصرخ' : 'Speak gently'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('38-goal-days'));
          await t.tap(find.text('30'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          s.setPrize(s.goals.first, 'رحلة إلى البحر مع العائلة');
          s.addGoal('أصلي الفجر في وقته', 'p:pr-0', 14);
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('39-goal'));
          await open(t, size, s, const PrizeScreen());
          fits(t);
          await picture(t, n('39-prize'));
          s.log()['g'] = {'h': 1};
          expect(s.rewardDue, true);
          await open(t, size, s, HomeScreen(key: UniqueKey(), onNewChild: () {}));
          fits(t);
          await picture(t, n('39-home-gift'));
          await t.tap(find.byKey(const ValueKey('reward')));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('39-reward'));
          await t.tap(find.bySemanticsLabel(s.rewards[1]));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          fits(t);
          expect((s.reward, s.rewardDue), (s.rewards[1], false));
          await close(t);
        });
        testWidgets('drawing', (t) async {
          final dir = Directory.systemTemp.createTempSync('art');
          addTearDown(() => dir.deleteSync(recursive: true));
          artFiles = ArtFiles(folder: () async => dir);
          final s = busy(lang: lang);
          await open(t, size, s, const DrawingsScreen());
          fits(t);
          await picture(t, n('50-drawings'));
          await open(t, size, s, const ColorScreen(page: 'cp-butterfly'));
          Future<void> work([int n = 6]) async {
            for (var i = 0; i < n && find.byType(WinView).evaluate().isEmpty; i++) {
              await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
              await t.pump(const Duration(milliseconds: 40));
            }
          }

          await work();
          final sheet = t.getRect(find.byKey(const ValueKey('sheet')));
          for (final (i, p) in const [Offset(.5, .45), Offset(.3, .3), Offset(.7, .3), Offset(.2, .8), Offset(.8, .8), Offset(.05, .5)].indexed) {
            await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'لون ${i * 2 + 1}' : 'Colour ${i * 2 + 1}'));
            await t.pump();
            await t.tapAt(sheet.topLeft + Offset(p.dx * sheet.width, p.dy * sheet.height));
            await work();
          }
          await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'لون 7' : 'Colour 7'));
          await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'فرشاة' : 'Brush'));
          await t.pump();
          await t.timedDragFrom(
            sheet.topLeft + Offset(sheet.width * .35, sheet.height * .93),
            Offset(sheet.width * .3, -14),
            const Duration(milliseconds: 300),
          );
          await work();
          fits(t);
          await picture(t, n('51-colour'));
          await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'انتهيت' : 'Finished'));
          await work(80);
          await t.pump(const Duration(seconds: 1));
          expect(find.byType(WinView), findsOneWidget);
          expect(File('${dir.path}/art/1/cp-butterfly.png').lengthSync(), greaterThan(5000));
          await close(t);
        });
        testWidgets('printables', (t) async {
          final s = busy(lang: lang, girl: true);
          for (final (k, p) in [(null, null), ('pc', null), ('en', null), ('tab', null), ('pg', 0), ('num', 3), for (var i = 0; i < 3; i++) ('tab', i)]) {
            await open(t, size, s, PrintablesScreen(key: UniqueKey(), kind: k, page: p));
            fits(t);
            await picture(t, n('60-print-$k-$p'));
          }
          await close(t);
        });
        testWidgets('games', (t) async {
          gameRandom = () => Random(7);
          final s = busy(lang: lang);
          await open(t, size, s, const GamesScreen());
          fits(t);
          await picture(t, n('40-games-closed'));
          s.openToday(true);
          await open(t, size, s, GamesScreen(key: UniqueKey()));
          fits(t);
          await picture(t, n('41-games'));
          for (final (i, g) in gameList.indexed) {
            await open(t, size, s, KeyedSubtree(key: UniqueKey(), child: g.$5()));
            await t.pump(const Duration(milliseconds: 1500));
            fits(t);
            await picture(t, n('42-$i-${g.$1}'));
            final id = levelIds[g.$1];
            if (id == null) continue;
            // the hardest level has the most things on the screen
            for (final x in i < 4 ? topics : topics.take(1)) {
              s.topic = x.$1;
              await open(t, size, s, KeyedSubtree(key: UniqueKey(), child: Level.of(id, 9, g.$5)));
              await t.pump(const Duration(milliseconds: 1500));
              fits(t);
            }
            await picture(t, n('43-$i-${g.$1}'));
          }
          await open(t, size, s, TopicScreen(next: () => const SizedBox()));
          fits(t);
          await picture(t, n('44-topics'));
          for (var i = 0; i < 4; i++) {
            s.levelDone('pairs', i, 1 + i % 3);
          }
          await open(t, size, s, LevelMap(id: 'pairs', title: ('الأزواج', 'Matching pairs'), game: () => const PairsScreen()));
          fits(t);
          await picture(t, n('45-levels'));
          await close(t);
        });
        testWidgets('stickers', (t) async {
          final s = newStore(lang: lang);
          await open(t, size, s, const StickersScreen());
          fits(t);
          await picture(t, n('46-stickers-0'));
          for (var i = 0; i < 13; i++) {
            s.finishSurah(114 - i);
          }
          for (var i = 0; i < 7; i++) {
            s.placeSticker(i, .2 + (i % 3) * .3, .2 + (i ~/ 3) * .25);
          }
          await open(t, size, s, StickersScreen(key: UniqueKey()));
          fits(t);
          await picture(t, n('46-stickers-2'));
          // touching one puts it on the page; dragging moves it
          await t.tap(find.bySemanticsLabel(RegExp(lang == 'ar' ? 'ملصق جديد' : 'New sticker')).first);
          await t.pump(const Duration(milliseconds: 500));
          expect(s.stickerAt(10), isNotNull);
          await t.tap(find.byType(Arrow).first);
          await t.pump(const Duration(milliseconds: 500));
          final before = s.stickerAt(0)!;
          await t.drag(find.bySemanticsLabel(lang == 'ar' ? 'ملصق 1' : 'Sticker 1'), const Offset(60, 60));
          await t.pump(const Duration(milliseconds: 500));
          expect(s.stickerAt(0)!.$1, greaterThan(before.$1));
          final page = t.getRect(find.byType(DragTarget<int>));
          await t.timedDragFrom(
            t.getCenter(find.byType(Draggable<int>).first),
            page.center - t.getCenter(find.byType(Draggable<int>).first),
            const Duration(milliseconds: 400),
          );
          await t.pump(const Duration(milliseconds: 500));
          expect([7, 8, 9].where((i) => s.stickerAt(i) != null).length, 1);
          fits(t);
          await picture(t, n('46-stickers-1'));
          await close(t);
        });
        testWidgets('room', (t) async {
          gameRandom = () => Random(7);
          final s = busy(lang: lang, girl: true), room = Room(s);
          room.on = {'d': '2', 'h': '4', 's': '2', 'n': '1'};
          Future<void> look(String name, Widget w) async {
            await open(t, size, s, KeyedSubtree(key: UniqueKey(), child: w));
            await t.pump(const Duration(milliseconds: 700));
            fits(t);
            await picture(t, n('45-$name'));
          }

          s.openToday(true);
          await look('games', const GamesScreen());
          await look('album-0', const AlbumScreen());
          room
            ..photo(1)
            ..photo(4);
          for (final i in [0, 1, 4]) {
            await look('room-$i', RoomScreen(time: i));
          }
          await look('album', const AlbumScreen());
          await look('plays', const PlaysScreen());
          for (final p in [...roomPlays, ...roomHobbies]) {
            await look('play-${p.$1}', roomPlay(p.$1));
          }
          await look('meal', const MealScreen(1));
          await look('pray', const PrayTogether(1));
          await look('teeth', const TeethScreen(0));
          await look('tidy', const TidyScreen());
          await look('sleep', const SleepScreen());
          await look('box', const GiftBoxScreen());
          await t.tap(find.bySemanticsLabel(pieceName('t3', lang == 'ar')));
          await t.pump(const Duration(milliseconds: 1500));
          fits(t);
          await picture(t, n('45-box-new'));
          // the happy end of an activity, with the gift of the week
          s.roomData.remove('gd');
          await open(t, size, s, RabbitScreen(key: UniqueKey()));
          for (final x in lang == 'ar' ? ['الجزرة', 'الماء', 'الفرشاة', 'الخس', 'السرير'] : ['Carrot', 'Water', 'Brush', 'Lettuce', 'Bed']) {
            await t.tap(find.bySemanticsLabel(x).last);
            await t.pump(const Duration(milliseconds: 1900));
            await t.pump(const Duration(milliseconds: 400));
          }
          await t.pump(const Duration(milliseconds: 600));
          fits(t);
          await picture(t, n('45-end'));
          await close(t);
        });
        for (final girl in [true, false]) {
          testWidgets('games of the room, ${girl ? 'hers' : 'his'}', (t) async {
            gameRandom = () => Random(7);
            final s = busy(lang: lang, girl: girl), ar = lang == 'ar', who = girl ? 'g' : 'b';
            var step = 0;
            Future<void> look(String name) async {
              fits(t);
              await picture(t, n('47-$who-$name-${step++}'));
            }

            Future<void> start(Widget w) async {
              step = 0;
              await open(t, size, s, KeyedSubtree(key: UniqueKey(), child: w));
              await t.pump(const Duration(milliseconds: 500));
            }

            Future<void> tap(String label, [int wait = 900]) async {
              await t.tap(find.bySemanticsLabel(label).last);
              for (var i = 0; i < wait ~/ 100; i++) {
                await t.pump(const Duration(milliseconds: 100));
              }
            }

            Rect scene() => t.getRect(find.byWidgetPredicate((w) => w is DragTarget<String>).first);
            Future<void> draw(List<Offset> way) async {
              final r = scene();
              Offset p(Offset o) => r.topLeft + Offset(r.width * o.dx, r.height * o.dy);
              final g = await t.startGesture(p(way.first));
              for (final x in way) {
                await g.moveTo(p(x));
                await t.pump(const Duration(milliseconds: 16));
              }
              await g.up();
              await t.pump(const Duration(milliseconds: 16));
            }

            // cooking, with every state of the bowl
            await start(const CookScreen());
            await look('cook');
            for (final x in ar ? ['البيض', 'الحليب', 'الطحين', 'الزبدة', 'البيض'] : ['Eggs', 'Milk', 'Flour', 'Butter', 'Eggs']) {
              await tap(x, 1000);
              await look('cook');
            }
            await t.pump(const Duration(milliseconds: 600));
            for (final n in [4, 9, 16, 40]) {
              await draw([for (var i = 0; i < n; i++) Offset(.5 + .22 * cos(i * 1.2), .68 + .04 * sin(i * 1.2))]);
              await look('cook');
            }
            await t.pump(const Duration(milliseconds: 1200));
            await t.pump(const Duration(milliseconds: 500));
            await look('cook');
            await tap(ar ? 'العجين' : 'The batter', 1600);
            await look('cook');
            await t.pump(const Duration(milliseconds: 2500));
            await t.pump(const Duration(milliseconds: 500));
            for (final x
                in ar
                    ? ['الرشات', 'الفراولة', 'الكرز', 'التوت', 'الشوكولاتة', 'القلب', 'الرشات']
                    : ['Sprinkles', 'Strawberry', 'Cherry', 'Blueberry', 'Chocolate', 'Heart', 'Sprinkles']) {
              await tap(x, 800);
              if (x == (ar ? 'الرشات' : 'Sprinkles')) await look('cook');
            }
            await look('cook');
            await tap(ar ? 'الكعكة جاهزة!' : 'The cake is ready!');
            await look('cook');

            // planting
            await start(const PlantScreen());
            for (final x in ar ? ['المجرفة', 'البذور', 'المجرفة', 'الماء', 'الشمس'] : ['Spade', 'Seeds', 'Spade', 'Water', 'Sun']) {
              await tap(x, 900);
              await look('plant');
              await t.pump(const Duration(seconds: 1));
              for (var i = 0; i < 25; i++) {
                await t.pump(const Duration(milliseconds: 100));
              }
            }
            await look('plant');

            await start(const SwimScreen());
            for (var i = 0; i < 70; i++) {
              await t.pump(const Duration(milliseconds: 50));
            }
            await look('swim');

            await start(const TidyScreen());
            await look('tidy');
            for (var i = 0; i < 12 && find.byType(Draggable<String>).evaluate().isNotEmpty; i++) {
              await t.tap(find.byType(Draggable<String>).first);
              await t.pump(const Duration(milliseconds: 400));
              await t.pump(const Duration(milliseconds: 900));
              if (i == 4 || i == 8) await look('tidy');
            }
            await t.pump(const Duration(milliseconds: 900));
            await look('tidy');
            // the hand that shows
            await start(const TeaScreen());
            await t.pump(const Duration(milliseconds: 2700));
            await t.pump(const Duration(milliseconds: 900));
            await look('hand');
            for (final x in ar ? ['الشاي', 'الشاي', 'السكر', 'النعناع', 'المعمول'] : ['Tea', 'Tea', 'Sugar', 'Mint', 'Maamoul']) {
              await tap(x);
            }
            await tap(ar ? (girl ? 'قدميه لجدتي باليمين' : 'قدمه لجدتي باليمين') : 'Serve it with your right hand');
            await look('visit');
            await start(const MealScreen(1));
            for (final x in ar ? ['الصابون', 'المنشفة', 'بسم الله'] : ['Soap', 'Towel', 'Bismillah']) {
              await tap(x);
            }
            for (var i = 0; i < 6; i++) {
              await t.tap(find.byType(Draggable<String>).at(i % 3));
              await t.pump(const Duration(milliseconds: 400));
              if (i == 1) await look('feed');
              await t.pump(const Duration(milliseconds: 1300));
            }
            await look('feed');
            await tap(ar ? 'الحمد لله' : 'Alhamdulillah');
            await look('feed');

            if (!girl) {
              s.openToday(true);
              await start(const GamesScreen());
              await look('games');
              for (var i = 0; i < 5; i++) {
                await start(BoyRoomScreen(time: i));
                await look('room$i');
              }
              await start(const WakeScreen());
              await look('wake');
              await tap(ar ? 'الشمس' : 'The sun');
              await look('wake');
              await tap(ar ? 'الحمد لله' : 'Alhamdulillah');
              await look('wake');
              await start(const FaceScreen());
              await tap(ar ? 'الماء' : 'Water', 1500);
              await draw([for (var i = 0; i < 70; i++) Offset(.5 + .1 * cos(i * 1.0), .57 + .06 * sin(i * 1.4))]);
              await look('wash');
              await start(const DressScreen(0));
              await look('dress');
              await start(const DressScreen(9));
              await look('dress9');
              await start(const BagScreen());
              await tap(ar ? 'الكتاب' : 'Book');
              await look('bag');
              await start(const SchoolScreen());
              await look('school');
              await tap(ar ? 'بسم الله، توكلت على الله' : 'Bismillah, tawakkaltu ala Allah');
              await look('school');
              await tap(ar ? 'الطريق' : 'The path');
              await tap(ar ? 'الطريق' : 'The path');
              await look('school');
              for (var i = 0; i < 6 && !Room(s).did('bschool'); i++) {
                await tap(ar ? 'الطريق' : 'The path');
              }
              await t.pump(const Duration(milliseconds: 800));
              await look('school');
              await start(const BallScreen());
              await look('ball');
              await start(const MealScreen(0));
              await tap(ar ? 'الصابون' : 'Soap');
              await tap(ar ? 'المنشفة' : 'Towel');
              await tap(ar ? 'بسم الله' : 'Bismillah');
              await look('meal');
              await start(const TeethScreen(0));
              await look('teeth');
              await start(const PrayTogether(1));
              await look('pray');
              await tap(ar ? 'الوضوء' : 'Wudu');
              while (find.bySemanticsLabel(ar ? 'تم' : 'Done').evaluate().isEmpty) {
                await tap(ar ? 'التالي' : 'Next', 200);
              }
              await tap(ar ? 'تم' : 'Done');
              await tap(ar ? 'ثوب الصلاة' : 'Thobe');
              await look('pray');
              await tap(ar ? 'نصلي معا' : 'Pray together');
              for (var i = 0; i < 4; i++) {
                await tap(ar ? 'التالي' : 'Next', 700);
              }
              await look('pray');
              await close(t);
              await start(const SleepScreen());
              await tap(ar ? 'باسمك اللهم أموت وأحيا' : 'Bismika Allahumma amutu wa ahya');
              await look('sleep');
            }
            await close(t);
          });
        }
        testWidgets('meanings', (t) async {
          final s = busy(lang: lang);
          await open(t, size, s, const MeaningsScreen());
          fits(t);
          await picture(t, n('60-meanings'));
          for (final id in [79, 112]) {
            await open(t, size, s, MeaningScreen(key: ValueKey(id), surah: content.surah(id)));
            fits(t);
            await picture(t, n('61-meaning-$id'));
            for (var k = 0; k < 9; k++) {
              final next = t.widgetList<Arrow>(find.byType(Arrow)).last.onTap;
              if (next == null) break;
              next();
              await t.pump();
              await t.pump(const Duration(seconds: 1));
              for (final w
                  in find
                      .byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('word'))
                      .hitTestable()
                      .evaluate()
                      .toList()
                      .skip(1)) {
                await t.tap(find.byWidget(w.widget));
              }
              await t.pump(const Duration(seconds: 1));
              fits(t);
              if (k == 0) await picture(t, n('62-words-$id'));
            }
            expect(find.text(lang == 'ar' ? 'فهمت' : 'I got it'), findsOneWidget);
            expect(s.meaningRead(id), true);
          }
          await close(t);
        });
        testWidgets('Ramadan', (t) async {
          await open(t, size, busy(lang: lang), const RamadanScreen());
          fits(t);
          await picture(t, n('60-ramadan'));
          for (final (i, p) in [Season.fasting, Season.eid].indexed) {
            await open(t, size, busy(lang: lang), RamadanScreen(key: UniqueKey(), preview: p));
            for (var k = 0; k < find.byType(PicTab).evaluate().length; k++) {
              await t.tap(find.byType(PicTab).at(k));
              await t.pump(const Duration(milliseconds: 400));
              fits(t);
              await picture(t, n('61-$i-$k'));
            }
          }
          await open(t, size, busy(lang: lang), RamadanScreen(key: UniqueKey(), preview: Season.fasting));
          await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'يوم 3' : 'Day 3'));
          await t.pump(const Duration(seconds: 1));
          fits(t);
          await picture(t, n('62-day'));
          await close(t);
        });
        testWidgets('after the prayer, Friday and the names of Allah', (t) async {
          final s = busy(lang: lang, girl: true), l = content.after;
          final from = l.indexWhere((x) => x.id == 'sub');
          for (final i in [0, from, 5, 6, 8]) {
            for (final x in l.take(i)) {
              while (s.afterSaid(x.id) < x.times) {
                s.sayAfter(x, l);
              }
            }
            for (var k = 0; k < 11 && l[i].times > 9; k++) {
              s.sayAfter(l[i], l);
            }
            await open(t, size, s, AfterScreen(key: UniqueKey()));
            fits(t);
            await picture(t, n('61-after-${l[i].id}'));
          }
          await open(
            t,
            size,
            s
              ..plan = [
                const [],
                ['pray', 'wudu'],
                const [],
                const [],
                const [],
                const [],
              ],
            DayScreen(key: UniqueKey(), slot: 1),
          );
          await t.tap(find.text(lang == 'ar' ? 'أصلي الفجر' : 'Pray Fajr'));
          await t.pump();
          await t.pump(const Duration(milliseconds: 700));
          await t.pump(const Duration(milliseconds: 700));
          expect(find.text(lang == 'ar' ? 'لاحقا' : 'Later'), findsOneWidget);
          fits(t);
          await picture(t, n('60-offer'));
          await t.tap(find.text(lang == 'ar' ? 'لاحقا' : 'Later'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          expect(find.text(lang == 'ar' ? 'لاحقا' : 'Later'), findsNothing);
          await open(t, size, s, FridayScreen(key: UniqueKey()));
          fits(t);
          final f = AppStore(MemoryKv(), now: () => DateTime(2026, 12, 25, 11))
            ..lang = lang
            ..setChild(name: 'سالم', girl: false)
            ..world = 'noor'
            ..duaHeard()
            ..setFriday('ghusl', true);
          await open(t, size, f, FridayScreen(key: UniqueKey()));
          fits(t);
          await picture(t, n('62-friday'));
          await open(t, size, f, HomeScreen(key: UniqueKey(), onNewChild: () {}));
          fits(t);
          await picture(t, n('63-home-friday'));
          await open(t, size, s, NamesScreen(key: UniqueKey()));
          await t.pump(const Duration(milliseconds: 500));
          fits(t);
          await picture(t, n('64-name'));
          await open(t, size, s, NamesScreen(key: UniqueKey(), all: true));
          fits(t);
          await picture(t, n('65-names'));
          await close(t);
        });
        testWidgets('prayer', (t) async {
          gameRandom = () => Random(7);
          await open(t, size, busy(lang: lang), const SalahScreen());
          fits(t);
          await picture(t, n('63-pray'));
          for (final w in [false, true]) {
            await open(t, size, busy(lang: lang), PrayOrderScreen(key: UniqueKey(), words: w));
            fits(t);
            await picture(t, n('64-order-$w'));
          }
          for (var i = 0; i < 2; i++) {
            await open(
              t,
              size,
              busy(lang: lang),
              Builder(
                key: UniqueKey(),
                builder: (c) => WatchScreen(
                  title: lang == 'ar' ? 'صلاة الفجر' : 'Fajr prayer',
                  steps: i == 0 ? prayerSteps(App.read(c), 2) : wuduAll(App.read(c)),
                  moving: i == 0 ? prayerMoving(App.read(c), 2) : null,
                ),
              ),
            );
            for (var k = 0; k < 40; k++) {
              fits(t);
              if (k == 1 || k == 14) await picture(t, n('65-$i-$k'));
              final next = find.bySemanticsLabel(lang == 'ar' ? 'التالي' : 'Next');
              if (t.widget<Arrow>(find.byType(Arrow).last).onTap == null) break;
              await t.tap(next.last);
              await t.pump(const Duration(milliseconds: 2600));
            }
          }
          await close(t);
        });
        testWidgets('parents', (t) async {
          await open(t, size, busy(lang: lang), const ParentsScreen());
          fits(t);
          await picture(t, n('10-parents'));
          for (var i = 0; i < ParentsScreen.count; i++) {
            final s = busy(lang: lang)..reminder = 17 * 60;
            await open(t, size, s, ParentsScreen(key: ValueKey(i), tab: i));
            fits(t);
            await picture(t, n('11-parents$i'));
          }
          final all = busy(lang: lang)..setParent(role: 'mother', name: 'أم عبد الرحمن', pic: 'tch-wave');
          for (final x in ['مريم', 'عبد الرحمن']) {
            all.addChild();
            all.setChild(name: x, girl: x == 'مريم');
          }
          await open(t, size, all, const ParentsScreen(key: ValueKey('me'), tab: 0));
          fits(t);
          await picture(t, n('11-parents-me'));
          all.setRiver(surah: true, su: 78);
          await open(t, size, all, const ParentsScreen(key: ValueKey('river'), tab: 4));
          expect(find.byType(DropdownButton<int>), findsOneWidget);
          fits(t);
          await picture(t, n('11-parents-river'));
          await open(t, size, all, const ParentsScreen(key: ValueKey('all')));
          fits(t);
          final s = busy(lang: lang)
            ..limit = 15
            ..used(900);
          await open(t, size, s, const StoriesScreen());
          fits(t);
          await picture(t, n('12-time-up'));
          await close(t);
        });
      });
    }
  }

  testWidgets('leaving a lesson needs the parents\' code, also with the phone\'s back button', (t) async {
    final s = newStore();
    await open(t, sizes['phone']!, s, HomeScreen(onNewChild: () {}));
    // the step "memorize" opens the map, where the child picks
    await t.tap(find.text('هيا نحفظ'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(MapScreen), findsOneWidget);
    await t.tap(find.bySemanticsLabel('سورة الفاتحة'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(LessonScreen), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('أدخلوا الرمز السري'), findsOneWidget);
    await picture(t, 'phone-ar-12-code');
    Finder key(String k) => find.descendant(of: find.byType(PinPad), matching: find.text(k));
    for (final k in ['1', '1', '1', '1']) {
      await t.tap(key(k));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('ليس صحيحا، جرب مرة أخرى'), findsOneWidget);
    for (final k in ['1', '2', '3', '4']) {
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
    await t.enterText(find.byType(TextField).first, 'سالم');
    await t.enterText(find.byKey(const ValueKey('age')), '12');
    expect(s.age, 12);
    await t.enterText(find.byKey(const ValueKey('age')), '1');
    expect(s.age, 12);
    await t.tap(find.text('6'));
    await t.pump();
    expect(s.age, 6);
    await t.tap(find.text('التالي'));
    await t.pump(const Duration(seconds: 1));
    for (var i = 0; i < 2; i++) {
      for (final k in ['1', '2', '3', '4']) {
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
