import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/app.dart';
import 'package:rabee/core/content.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/after.dart';
import 'package:rabee/screens/day.dart';
import 'package:rabee/screens/own.dart';
import 'package:rabee/screens/salah.dart';
import 'package:rabee/widgets/fit.dart';

import 'helpers.dart';

/// The app's texts as if [more] were recorded too, at the end of the list.
Content withLines(List<String> more) {
  final j = jsonDecode(source) as Json;
  final sara = j['sara'] as List;
  sara.addAll(more.where((x) => !sara.contains(x)));
  return Content.parse(jsonEncode(j));
}

final source = contentSource();

void main() {
  late SilentSound sound;
  Future<Content> open(WidgetTester t, AppStore s, Widget home, {Content? content}) async {
    final c = content ?? readContent();
    sound = SilentSound(length: const Duration(seconds: 6));
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RabeeApp(store: s, content: c, sound: sound, home: home));
    await t.pump(const Duration(milliseconds: 100));
    return c;
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  }

  Widget prayer() => Builder(
    builder: (c) => WatchScreen(title: 'صلاة الفجر', steps: prayerSteps(App.read(c), 2), moving: prayerMoving(App.read(c), 2)),
  );

  testWidgets('the rising words are said once: with the step, not also before it', (t) async {
    late (String, String)? Function(int) moving;
    await open(
      t,
      newStore(),
      Builder(
        builder: (c) {
          moving = prayerMoving(App.read(c), 2);
          return const SizedBox();
        },
      ),
    );
    final all = readContent().prayers[2]!, rising = all.indexWhere((x) => x.pose == 4);
    expect(all[rising].say, startsWith('سمع الله لمن حمده'));
    expect((moving(rising), moving(rising + 1)?.$1), (null, 'الله أكبر'));
    await close(t);
  });

  testWidgets('a recorded step of the prayer is heard to its end, as many times as it is said, and can be heard again', (t) async {
    final all = readContent().prayers[2]!, c = await open(t, newStore(), prayer(), content: withLines([for (final x in all) x.say]));
    int times(String l) => sound.said.where((x) => x == 'assets/web/sara/${c.sara[l]}.mp3').length;
    expect(times(all[0].say), 1);
    await t.pump(const Duration(seconds: 1));
    expect(find.text(all[0].ar), findsOneWidget);
    await t.tap(find.bySemanticsLabel('اسمع مرة أخرى'));
    await t.pump(const Duration(milliseconds: 100));
    expect(times(all[0].say), 2);
    // to the bowing: its words first, then three times its own
    for (var i = 0; i < 200 && find.text('الركوع').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(times(all[1].say), 1);
    for (var i = 0; i < 34; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    expect((times('سبحان ربي العظيم'), find.text('الركوع').evaluate().length), (3, 1));
    // it goes on to the end by itself, and does not start again
    for (var i = 0; i < 700; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(find.text(all.last.ar), findsOneWidget);
    expect(find.bySemanticsLabel('شغل'), findsOneWidget);
    await close(t);
  });

  testWidgets('a step without a recording stays as long as reading takes', (t) async {
    final c = readContent();
    if (c.sara.containsKey('سبحان ربي العظيم')) return;
    await open(t, newStore(), prayer());
    t.widget<Arrow>(find.byType(Arrow).last).onTap!();
    await t.pump(const Duration(milliseconds: 100));
    final second = c.prayers[2]![1];
    expect(find.text(second.ar), findsOneWidget);
    expect(find.bySemanticsLabel('اسمع مرة أخرى'), findsNothing);
    await t.pump(const Duration(seconds: 3));
    expect(find.text(second.ar), findsOneWidget);
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(find.text(second.ar), findsNothing);
    await close(t);
  });

  testWidgets('a name of Allah is heard, then what it means where that is recorded; in English the name only', (t) async {
    for (final (lang, i, more) in [('ar', 0, true), ('ar', 60, false), ('en', 0, false)]) {
      final s = newStore(lang: lang), c = readContent(), x = c.names[i];
      await open(
        t,
        s,
        NamesScreen(key: UniqueKey(), first: i),
        content: c,
      );
      await t.pump(const Duration(seconds: 20));
      sound.said.clear();
      await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'استمع' : 'Listen'));
      await t.pump(const Duration(seconds: 7));
      await t.pump(const Duration(seconds: 7));
      expect(sound.said, ['assets/web/sara/${c.sara[x.ar]}.mp3', if (more) 'assets/web/sara/${c.sara[x.mean.replaceAll('.', '')]}.mp3']);
      await close(t);
    }
  });

  testWidgets('a ticked prayer offers the adhkar after it, once in twenty minutes, and never for another day', (t) async {
    var now = DateTime(2026, 12, 24, 13);
    final s = newStore(now: () => now)
      ..plan = [
        const [],
        ['pray', 'wudu'],
        ['pray', 'wudu'],
        const [],
        const [],
        const [],
      ];
    await open(t, s, const DayScreen(slot: 1));
    final offer = find.text('هيا نقول أذكار بعد الصلاة');
    Future<void> tick(String what) async {
      await t.tap(find.text(what).last);
      await t.pump();
      await t.pump(const Duration(milliseconds: 700));
      await t.pump(const Duration(milliseconds: 700));
    }

    await tick('أتوضأ');
    expect(offer, findsNothing);
    await tick('أصلي الفجر');
    expect(offer, findsOneWidget);
    await t.tapAt(const Offset(195, 30)); // beside it
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 1));
    expect(offer, findsNothing);
    await open(t, s, DayScreen(key: UniqueKey(), slot: 2));
    await tick('أصلي الظهر');
    expect((s.prayed(1), offer.evaluate().length), (true, 0));
    s.setPrayed(1, false);
    now = now.add(const Duration(minutes: 21));
    await open(t, s, DayScreen(key: UniqueKey(), slot: 2));
    await tick('أصلي الظهر');
    await t.tap(find.text('هيا'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(AfterScreen), findsOneWidget);
    await close(t);
  });

  testWidgets('something of the child\'s own goes into the day and is ticked', (t) async {
    final s = newStore()..plan = readyDay;
    await open(t, s, const DayScreen(edit: true, slot: 0));
    await t.tap(find.bySemanticsLabel('شيء جديد'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextField), 'أسقي وردتي');
    await t.tap(find.bySemanticsLabel('صورة 4'));
    await t.pump();
    await t.tap(find.text('أضف'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    final id = s.ownIds.single;
    expect((s.ownName(id), s.ownPicture(id), s.plan![0].last), ('أسقي وردتي', ownPictures[3], '@$id'));
    s.tick(0, '@$id', true);
    expect(s.habitOn(id), true);
    await close(t);
  });

  testWidgets('a goal: chosen, marked, and the gift opens after the last day', (t) async {
    var now = DateTime(2027, 1, 5, 10);
    final s = newStore(now: () => now);
    await open(t, s, const GoalsScreen());
    Future<void> tap(Finder f) async {
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(seconds: 2));
    }

    await tap(find.bySemanticsLabel('أقرأ كل يوم قصة'));
    await tap(find.text('7'));
    s.setPrize(s.goals.single, 'لعبة جديدة');
    now = DateTime(2027, 1, 11, 10);
    final g = s.goals.single;
    for (var i = 0; i < 6; i++) {
      if (!g.did(i)) s.markGoal(g, i);
    }
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(WinView), findsNothing);
    await tap(find.text('أنجزته اليوم'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('هديتك: لعبة جديدة'), findsOneWidget);
    await close(t);
  });
}
