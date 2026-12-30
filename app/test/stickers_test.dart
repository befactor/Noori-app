import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/album.dart';
import 'package:rabee/core/art.dart';
import 'package:rabee/core/photos.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/screens/draw.dart';
import 'package:rabee/screens/home.dart';
import 'package:rabee/screens/scenes.dart';
import 'package:rabee/screens/stickers.dart';

import 'helpers.dart';
import 'look.dart';

/// Remembers what the app wanted to save.
class FakePhotos extends PhotoSaver {
  Saved answer = Saved.yes;
  final got = <(Uint8List, String)>[];
  @override
  Future<Saved> save(Uint8List png, String name) async {
    got.add((png, name));
    return answer;
  }
}

void nothingToScroll(WidgetTester t) {
  for (final s in t.stateList<ScrollableState>(find.byType(Scrollable))) {
    if (s.context.findAncestorWidgetOfExactType<PageView>() != null || s.context.findAncestorWidgetOfExactType<TextField>() != null) continue;
    expect(s.position.maxScrollExtent, lessThan(1), reason: 'something has to be scrolled');
  }
  expect(t.takeException(), isNull);
}

/// A phone that kept the first sticker book: six earned stickers, four of them on its pages.
AppStore oldPhone() {
  final kv = MemoryKv();
  kv.data['rabee.child.1'] = jsonEncode({
    'child': {'name': 'سالم', 'age': 6, 'gender': 'boy'},
    'stickers': 6,
    'stBook': {
      '0': [.2, .2],
      '1': [.5, .2],
      '2': [.8, .2],
      '4': [.5, .5],
    },
  });
  return AppStore(kv, now: () => day1);
}

void main() {
  setUpAll(() async {
    await fonts();
    final icons = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  });
  tearDown(() => photos = const PhotoSaver());

  group('saved progress', () {
    test('the first sticker book moves into the album and loses nothing', () {
      final s = oldPhone();
      expect(s.album.map((e) => e.picture), ['sk-star', 'dy-rab', 'dy-lantern', 'g/panda']);
      expect(s.album.every((e) => !e.own && e.name == null), isTrue);
      expect((s.stickers, s.stickersToPlace), (6, 2));
      // a waiting sticker is used first, so nothing new is made
      expect(s.addSticker('st-bus', 'صليت صلواتي'), 4);
      expect((s.album.length, s.stickersToPlace, s.album.last.own, s.album.last.day), (5, 1, false, '2027-01-05'));
      s.addSticker('st-bus', 'أ');
      s.addSticker('st-cow', 'ب');
      expect((s.album.length, s.stickersToPlace, s.album.last.own, s.stickers), (7, 0, true, 6));
    });

    test('it stays after the app is opened again, and a new earned sticker waits', () {
      final kv = MemoryKv(), s = AppStore(kv, now: () => day1);
      s.finishSurah(114);
      s.addSticker('g/apple', 'حفظت سورة الناس');
      s.nextPaper(1, 6);
      s.setScene('farm', [const Stuck('st-cow', 40, 60.5, 20, turned: true)]);
      final again = AppStore(kv, now: () => day1);
      expect(again.album.single, (picture: 'g/apple', name: 'حفظت سورة الناس', day: '2027-01-05', own: false));
      expect((again.paperOf(0), again.paperOf(1), again.paperOf(2)), (0, 2, 2));
      expect(again.scene('farm').single.record, ['st-cow', 40, 60.5, 20, 1]);
      again.finishPortion();
      expect((again.stickersToPlace, again.album.length), (1, 1));
    });

    test('a record of the web app is read as it is', () {
      final kv = MemoryKv();
      kv.data['rabee.child.1'] = jsonEncode({
        'stickers': 2,
        'stk': [
          {'t': 'space', 'c': 0, 'in': 1, 'x': 14, 'y': 12},
          {'t': 'moon', 'c': 1},
          {'f': 1, 'in': 1, 'i': 'st-bus', 'n': 'نظفت أسناني', 'd': '2026-12-28'},
        ],
        'bkc': [3, null],
        'scn': {
          'city': [
            ['st-bus', 50, 60, 28, 0],
          ],
        },
      });
      final s = AppStore(kv, now: () => day1);
      expect(s.album.map((e) => e.picture), ['ty-rocket', 'st-bus']);
      expect((s.stickersToPlace, s.paperOf(0), s.paperOf(1), s.scene('city').length), (1, 3, 1, 1));
      s.nextPaper(1, 6);
      expect(s.paperOf(1), 2);
    });

    test('an earned sticker can not be removed, one that the child added can', () {
      final s = oldPhone()
        ..addSticker('a', '1')
        ..addSticker('b', '2')
        ..addSticker('c', '3');
      s.removeSticker(0);
      expect(s.album.length, 7);
      s.removeSticker(6);
      expect((s.album.length, s.stickersToPlace), (6, 0));
      s.changeSticker(0, 'st-cow');
      expect(s.album.first.picture, 'st-cow');
    });

    test('every picture of the album and the scenes is in the app', () {
      final a = content.album;
      expect((a.families.length, a.achievements.length, a.scenes.length, a.times.length), (9, 15, 10, 5));
      final all = {
        for (final f in a.families) ...[f.icon, ...f.pictures],
        for (final x in a.achievements) x.picture,
        for (final s in a.scenes) ...s.pictures,
      }.map(stickerImg);
      for (final p in [
        ...all,
        for (final s in a.scenes)
          for (final g in [true, false]) s.picture(girl: g),
      ]) {
        expect(File(p).existsSync(), isTrue, reason: p);
      }
    });
  });

  const phone = Size(390, 844);
  for (final (name, size, lang) in [
    ('phone', phone, 'ar'),
    ('small', const Size(360, 640), 'ar'),
    ('tiny', const Size(320, 568), 'ar'),
    ('tablet', const Size(834, 1112), 'ar'),
    ('phone', phone, 'en'),
    ('tiny', const Size(320, 568), 'en'),
  ]) {
    String n(String x) => '$name-$lang-$x';
    String tr(String ar, String en) => lang == 'ar' ? ar : en;
    Finder l(String ar, String en) => find.bySemanticsLabel(tr(ar, en));
    Future<void> tap(WidgetTester t, Finder f) async {
      await t.tap(f);
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    testWidgets('$name $lang: the album, from an achievement to its sticker', (t) async {
      final s = newStore(lang: lang)
        ..finishSurah(114)
        ..finishSurah(112);
      await open(t, s, const StickersScreen(), size: size);
      nothingToScroll(t);
      await picture(t, n('0-album-empty'));
      expect(find.byType(CountDot), findsOneWidget);
      await tap(t, l('لديك ملصق جديد، ماذا أنجزت؟', 'You have a new sticker، What did you achieve?'));
      nothingToScroll(t);
      await picture(t, n('1-what'));
      // a surah
      await tap(t, l('حفظت سورة', 'I memorized a surah'));
      nothingToScroll(t);
      await picture(t, n('2-surah'));
      await tap(t, l('سورة الناس', 'Surah An-Nas'));
      nothingToScroll(t);
      await tap(t, l('المزرعة', 'Farm'));
      await picture(t, n('4-pictures'));
      await tap(t, l('ملصق 1', 'Sticker 1'));
      await t.pump(const Duration(seconds: 1));
      expect((s.album.single.picture, s.album.single.name, s.stickersToPlace), ('st-cow', tr('حفظت سورة الناس', 'I memorized Surah An-Nas'), 1));
      // for how long; the arrow goes back one step
      await tap(t, l('لديك ملصق جديد، ماذا أنجزت؟', 'You have a new sticker، What did you achieve?'));
      await tap(t, l('نظفت أسناني', 'I brushed my teeth'));
      await tap(t, l('رجوع', 'Back'));
      await tap(t, l('رتبت غرفتي وحدي', 'I tidied my room by myself'));
      nothingToScroll(t);
      await picture(t, n('3-time'));
      await tap(t, l('أسبوع', 'A week'));
      await tap(t, l('الشارع', 'Street'));
      await tap(t, l('ملصق 2', 'Sticker 2'));
      expect(s.album.last.name, tr('رتبت غرفتي وحدي لمدة أسبوع', 'I tidied my room by myself for a week'));
      expect(s.stickersToPlace, 0);
      // own words
      await tap(t, l('ألصق إنجازا جديدا', 'Add a new achievement'));
      await tap(t, l('إنجاز آخر', 'Something else'));
      await t.enterText(find.byType(TextField), tr('ركبت الدراجة', 'I rode my bike'));
      await t.pump(const Duration(milliseconds: 300));
      nothingToScroll(t);
      await picture(t, n('3-words'));
      await tap(t, l('التالي', 'Next'));
      await tap(t, l('طعامي', 'Food'));
      await tap(t, l('ملصق 3', 'Sticker 3'));
      expect((s.album.last.name, s.album.last.own), (tr('ركبت الدراجة', 'I rode my bike'), true));
      s.addSticker('st-whale', tr('ذهبت إلى الحمام بنفسي لمدة أسبوعين', 'I went to the bathroom by myself for two weeks'));
      s.finishPortion();
      await t.pump(const Duration(seconds: 4));
      nothingToScroll(t);
      await picture(t, n('5-album'));
      // open one, change its picture, remove it
      await tap(t, l('ركبت الدراجة', 'I rode my bike'));
      nothingToScroll(t);
      await picture(t, n('6-one'));
      await tap(t, l('غير الملصق', 'Change the picture'));
      await tap(t, l('ملصق 4', 'Sticker 4'));
      expect(s.album[2].picture, 'sk-sun');
      await tap(t, l('ركبت الدراجة', 'I rode my bike'));
      await tap(t, l('أزله', 'Remove'));
      expect(s.album.length, 3);
      s
        ..addSticker('st-bee', '1')
        ..addSticker('st-bus', '2');
      await t.pump();
      await tap(t, l('الصفحة التالية', 'Next page'));
      expect(l('2', '2'), findsOneWidget);
      final paper = s.paperOf(1);
      await tap(t, l('لون الصفحة', 'Page colour'));
      expect(s.paperOf(1), paper + 1);
      await close(t);
    });

    testWidgets('$name $lang: a scene is made and saved', (t) async {
      final s = newStore(lang: lang), fake = FakePhotos();
      photos = fake;
      s.setScene('farm', [const Stuck('st-barn', 70, 50, 36), const Stuck('st-cow', 30, 76, 24)]);
      await open(t, s, const StickersScreen(scenes: true), size: size);
      nothingToScroll(t);
      await picture(t, n('7-scenes'));
      await tap(t, l('المدينة', 'The city'));
      nothingToScroll(t);
      await picture(t, n('8-scene-empty'));
      final board = t.getRect(find.byType(DragTarget<String>)), first = find.byType(Draggable<String>).first;
      List<Stuck> now() => s.scene('city');
      // dragged from the tray
      final from = t.getCenter(first), to = board.topLeft + Offset(board.width * .14, board.height * .25);
      await t.timedDragFrom(from, to - from + const Offset(0, 24), const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 300));
      expect(now().length, 1);
      expect((now()[0].x - 14).abs() < 4 && (now()[0].y - 25).abs() < 4, isTrue, reason: '${now()[0].record}');
      // a touch puts one too, then the tools
      await tap(t, l('ملصق جديد 2', 'New sticker 2'));
      expect(now().length, 2);
      final size0 = now()[1].size;
      await tap(t, l('أكبر', 'Bigger'));
      expect(now()[1].size, greaterThan(size0));
      await tap(t, l('أصغر', 'Smaller'));
      await tap(t, l('أدره', 'Turn'));
      expect(now()[1].turned, isTrue);
      // moved with the finger
      final was = now()[0];
      await t.timedDrag(l('ملصق 1', 'Sticker 1'), Offset(board.width * .3, 0), const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 300));
      expect((now()[0].x - was.x - 30).abs(), lessThan(4));
      expect((now()[0].y - was.y).abs(), lessThan(1));
      await picture(t, n('9-scene'));
      nothingToScroll(t);
      await tap(t, l('أزله', 'Remove'));
      expect(now().length, 1);
      await tap(t, l('تراجع', 'Undo'));
      expect(now().length, 2);
      // the picture
      await t.tap(l('احفظ في الصور', 'Save to photos'));
      for (var i = 0; i < 12; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await t.pump(const Duration(milliseconds: 60));
      }
      expect(fake.got.single.$2, 'rabee-city');
      final im = await t.runAsync(() async => (await (await ui.instantiateImageCodec(fake.got.single.$1)).getNextFrame()).image);
      expect((im!.width, im.height), (1080, 1350));
      if (name == 'phone' && lang == 'ar') File('$shots/saved-scene.png').writeAsBytesSync(fake.got.single.$1);
      expect(find.text(tr('حفظت الصورة في صور الهاتف', 'The picture is in your photos')), findsOneWidget);
      await picture(t, n('9-scene-saved'));
      await close(t);
    });
  }

  testWidgets('no more than forty in one scene', (t) async {
    final s = newStore()..setScene('sea', [for (var i = 0; i < 40; i++) Stuck('st-fish', 5.0 + i * 2, 50, 12)]);
    await open(t, s, SceneScreen(scene: content.album.scenes[2]));
    await t.tap(find.bySemanticsLabel('ملصق جديد 1'));
    await t.pump(const Duration(milliseconds: 400));
    expect(s.scene('sea').length, 40);
    expect(find.textContaining('امتلأ المشهد'), findsOneWidget);
    await close(t);
  });

  testWidgets('a drawing is saved to the photos; a refusal is told kindly', (t) async {
    final dir = Directory.systemTemp.createTempSync(), fake = FakePhotos()..answer = Saved.refused;
    photos = fake;
    artFiles = ArtFiles(folder: () async => dir);
    addTearDown(() => artFiles = ArtFiles());
    final s = newStore();
    await open(t, s, const ColorScreen(page: 'free'));
    // the picture is made and written for real: a slow machine gets the time it needs
    Future<void> work([Finder? until]) async {
      for (var i = 0; i < 10 || (until != null && until.evaluate().isEmpty && i < 250); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    await work();
    await t.timedDrag(find.byKey(const ValueKey('sheet')), const Offset(120, 60), const Duration(milliseconds: 300));
    await work();
    await t.tap(find.bySemanticsLabel('انتهيت'));
    await work(find.bySemanticsLabel('احفظ في الصور'));
    await picture(t, 'draw-end');
    await t.tap(find.bySemanticsLabel('احفظ في الصور'));
    await work(find.textContaining('اطلب من والديك'));
    expect(fake.got.single.$2, 'rabee-free');
    expect(find.textContaining('اطلب من والديك'), findsOneWidget);
    await picture(t, 'draw-refused');
    dir.deleteSync(recursive: true);
    await close(t);
  });

  testWidgets('the door of the home page says how many wait', (t) async {
    final s = newStore()
      ..finishSurah(114)
      ..finishSurah(113);
    await open(t, s, HomeScreen(onNewChild: () {}));
    expect(find.byType(CountDot), findsOneWidget);
    await picture(t, 'home');
    s
      ..addSticker('st-bus', 'أ')
      ..addSticker('st-bus', 'ب');
    await t.pump();
    expect(find.byType(CountDot), findsNothing);
    await close(t);
  });
}
