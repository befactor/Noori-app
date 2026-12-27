import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/art.dart';
import 'package:rabee/screens/certificate.dart';
import 'package:rabee/screens/day.dart';
import 'package:rabee/screens/draw.dart';
import 'package:rabee/screens/parents.dart';
import 'package:rabee/screens/printables.dart';
import 'package:rabee/screens/race.dart';
import 'package:rabee/widgets/timed.dart';

import 'helpers.dart';
import 'look.dart';
import 'screens_test.dart' show fits;

const _sizes = {'small': Size(320, 568), 'phone': Size(390, 844), 'tablet': Size(834, 1112)};

/// The things the web app had and the phone app did not: certificate, weekly goal, eraser, what counts as screen time, times in the report.
void main() {
  setUpAll(fonts);
  for (final lang in ['ar', 'en']) {
    for (final MapEntry(key: name, value: size) in _sizes.entries) {
      String n(String x) => 'items-$name-$lang-$x';
      testWidgets('$name $lang certificate', (t) async {
        final s = newStore(lang: lang, girl: true, name: 'عبير بنت عبد الرحمن')..finishSurah(112);
        await open(t, s, CertificateScreen(surah: content.surah(112)), size: size);
        fits(t);
        await picture(t, n('1-certificate'));
        (int, String)? printed;
        final was = printPage;
        addTearDown(() => printPage = was);
        printPage = (png, title) async {
          printed = (png.length, title);
          return true;
        };
        s.pin = null;
        await t.pump();
        await t.tap(find.text(lang == 'ar' ? 'اطبع الشهادة' : 'Print it'));
        for (var i = 0; i < 20 && printed == null; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          await t.pump();
        }
        expect(printed!.$1, greaterThan(20000));
        await t.pump(const Duration(seconds: 1));
        await open(
          t,
          s,
          Scaffold(
            body: Builder(
              builder: (c) => Center(
                child: SingleChildScrollView(
                  child: RaceEnd(won: true, medal: 3, onMap: () {}, onAgain: () {}, onPaper: paperOf(c, content.surah(112))),
                ),
              ),
            ),
          ),
          size: size,
        );
        expect(find.text(lang == 'ar' ? 'شهادتي' : 'My certificate'), findsOneWidget);
        await close(t);
      });
      testWidgets('$name $lang weekly chart', (t) async {
        final s = newStore(lang: lang)..weekGoal = 20;
        for (final d in s.week.take(3)) {
          for (var i = 0; i < 5; i++) {
            s.setPrayed(i, true, d);
          }
          s.setHabit('d0', true, d);
        }
        for (final d in s.weekAt(1)) {
          s.setPrayed(0, true, d);
        }
        await open(t, s, const DayScreen(), size: size);
        await t.tap(find.text(lang == 'ar' ? 'يوم جاهز' : 'A ready day'));
        await t.pump(const Duration(seconds: 1));
        await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'أسبوعي' : 'My week'));
        await t.pump(const Duration(seconds: 1));
        fits(t);
        await picture(t, n('2-week'));
        await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'الأسبوع السابق' : 'The week before'));
        await t.pump(const Duration(seconds: 1));
        expect(find.text(s.of(7, 20)), findsOneWidget);
        fits(t);
        await picture(t, n('3-week-before'));
        await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'الأسبوع التالي' : 'The week after'));
        await t.pump(const Duration(seconds: 1));
        // 18 are done, so two more bring the reward, once
        for (final d in s.isAr ? ['أحد', 'اثنين'] : ['Sun', 'Mon']) {
          await t.tap(find.text(lang == 'ar' ? 'عاداتي' : 'My habits'));
          await t.pump(const Duration(seconds: 1));
          await t.tap(find.bySemanticsLabel('${lang == 'ar' ? 'أساعد والدي' : 'Helping'} $d'));
          await t.pump(const Duration(seconds: 1));
        }
        expect(s.reward, s.rewards.first);
        expect(s.rewardWaits, s.rewards.first);
        await picture(t, n('4-won'));
        await t.tap(find.text(lang == 'ar' ? 'الحمد لله' : 'Alhamdulillah'));
        await t.pump(const Duration(seconds: 1));
        expect(s.weekWon(), isFalse);
        s.hideHabit('d1', true);
        await t.pump(const Duration(seconds: 1));
        expect(find.text(lang == 'ar' ? 'أساعد والدي' : 'Helping'), findsNothing);
        await close(t);
      });
      testWidgets('$name $lang drawing tools', (t) async {
        final dir = Directory.systemTemp.createTempSync('art');
        addTearDown(() => dir.deleteSync(recursive: true));
        artFiles = ArtFiles(folder: () async => dir);
        await open(
          t,
          newStore(lang: lang),
          const ColorScreen(page: 'cp-butterfly'),
          size: size,
        );
        Future<void> work() async {
          for (var i = 0; i < 8; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
            await t.pump(const Duration(milliseconds: 40));
          }
        }

        await work();
        final sheet = find.byKey(const ValueKey('sheet')), r = t.getRect(sheet);
        Future<int> colour(Offset p) async {
          final b = t.renderObject<RenderBox>(find.byKey(const ValueKey('shot'))) as dynamic;
          late int out;
          await t.runAsync(() async {
            final im = await b.toImage(pixelRatio: 1.0) as ui.Image, d = (await im.toByteData())!;
            final o = r.topLeft + Offset(p.dx * r.width, p.dy * r.height), i = (o.dy.round() * im.width + o.dx.round()) * 4;
            out = Uint8List.sublistView(d)[i] << 16 | Uint8List.sublistView(d)[i + 1] << 8 | Uint8List.sublistView(d)[i + 2];
          });
          return out;
        }

        Future<void> line(double y) async {
          await t.timedDragFrom(r.topLeft + Offset(r.width * .2, r.height * y), Offset(r.width * .6, 0), const Duration(milliseconds: 300));
          await work();
        }

        Finder tool(String ar, String en) => find.bySemanticsLabel(lang == 'ar' ? ar : en);
        const at = Offset(.5, .955);
        await t.tap(tool('فرشاة', 'Brush'));
        await t.tap(tool('سمك الخط 2', 'Thickness 2'));
        await t.pump(const Duration(milliseconds: 300));
        await line(at.dy);
        final red = await colour(at);
        expect(red, isNot(0xFFFFFF));
        fits(t);
        await picture(t, n('5-brush'));
        await t.tap(tool('ممحاة', 'Eraser'));
        await t.pump(const Duration(milliseconds: 300));
        await line(at.dy);
        expect(await colour(at), 0xFFFFFF);
        await t.tap(tool('تراجع', 'Undo'));
        await work();
        expect(await colour(at), red);
        // stickers: one touch puts one, the eraser takes it off again
        const spot = Offset(.12, .12);
        final empty = await colour(spot);
        await t.tap(tool('ملصقات', 'Stickers'));
        await t.pump(const Duration(milliseconds: 300));
        await t.tap(tool('قلب', 'Heart'));
        await t.pump(const Duration(milliseconds: 300));
        await t.tapAt(r.topLeft + Offset(spot.dx * r.width, spot.dy * r.height));
        await work();
        fits(t);
        await picture(t, n('5-stickers'));
        expect(await colour(spot), isNot(empty));
        await t.tap(tool('ممحاة', 'Eraser'));
        await t.tapAt(r.topLeft + Offset(spot.dx * r.width, spot.dy * r.height));
        await work();
        expect(await colour(spot), empty);
        await t.tap(tool('تراجع', 'Undo'));
        await work();
        expect(await colour(spot), isNot(empty));
        await t.tap(tool('تراجع', 'Undo'));
        await work();
        expect(await colour(spot), empty);
        await t.tap(tool('ورقة جديدة', 'New page'));
        await work();
        expect(await colour(at), 0xFFFFFF);
        await t.tap(tool('تراجع', 'Undo'));
        await work();
        expect(await colour(at), red);
        await close(t);
      });
      testWidgets('$name $lang parents see the times', (t) async {
        final s = newStore(lang: lang)
          ..limit = 15
          ..used(600)
          ..spent(5400)
          ..spent(700, surah: 112)
          ..spent(400, surah: 114)
          ..spent(100, surah: 108);
        for (final (i, x) in [1, 5, 7, 13, 14].indexed) {
          await open(
            t,
            s,
            ParentsScreen(key: ValueKey(i), tab: x),
            size: size,
          );
          fits(t);
          await picture(t, n('6-parents-$x'));
        }
        await close(t);
      });
    }
  }

  testWidgets('a parent takes stories out of the screen time', (t) async {
    final s = newStore()
      ..limit = 15
      ..used(15 * 60);
    await open(t, s, const Timed('stories', child: Text('قصة')));
    expect(find.text('قصة'), findsNothing);
    s.setCounts('stories', false);
    await t.pump();
    expect(find.text('قصة'), findsOneWidget);
    final was = s.usedToday;
    await t.pump(const Duration(seconds: 30));
    expect(s.usedToday, was);
    await close(t);
  });

  testWidgets('the minutes in the app are counted', (t) async {
    final s = newStore();
    await open(t, s, const Clock(child: Text('ربيع')));
    await t.pump(const Duration(seconds: 61));
    expect(s.spentOn(s.today), 60);
    await close(t);
  });
}
