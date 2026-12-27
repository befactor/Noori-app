import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/clothes.dart';
import 'package:rabee/core/room.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/games.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/screens/room.dart';
import 'package:rabee/screens/room_play.dart';

import 'helpers.dart';

/// The rules of the wardrobe, and every activity played to its happy end by touching what a child would touch.
void main() {
  final content = readContent();

  Future<Room> open(WidgetTester t, Widget w, {AppStore? store}) async {
    gameRandom = () => Random(3);
    final s = store ?? newStore(girl: true, name: 'مريم');
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RabeeApp(store: s, content: content, sound: SilentSound(), home: w));
    await t.pump(const Duration(milliseconds: 500));
    return Room(s);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 3));
  }

  Future<void> touch(WidgetTester t, String label, {int wait = 500}) async {
    await t.tap(find.bySemanticsLabel(label).last);
    await t.pump(Duration(milliseconds: wait));
    await t.pump(const Duration(milliseconds: 400));
  }

  /// Moves a finger to and fro over a place of the scene.
  Future<void> rub(WidgetTester t, Offset at) async {
    final box = t.getRect(find.byType(DragTarget<String>)), p = box.topLeft + Offset(box.width * at.dx, box.height * at.dy);
    final g = await t.startGesture(p);
    for (var i = 0; i < 160; i++) {
      await g.moveTo(p + Offset(i.isEven ? 30 : -30, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await t.pump(const Duration(milliseconds: 500));
  }

  test('what goes together', () {
    final Outfit o = {'b': '1', 'k': '2', 'h': '4', 's': '1'};
    expect(dressed(o), isTrue);
    putOn(o, 'd2');
    expect(o.keys.toSet(), {'d', 'h', 's'});
    putOn(o, 'r3');
    expect(o['h'], isNull);
    putOn(o, 'h1');
    expect(o['r'], isNull);
    putOn(o, 'b1');
    expect(o['d'], isNull);
    putOn(o, 'k1');
    expect(dressed(o), isTrue);
    putOn(o, 'p1');
    expect(o.keys.toSet(), {'p', 's'});
  });

  test('she is always decently covered, and every layer has a picture', () {
    final r = Random(1), pictures = {...clothesBox.keys};
    for (var n = 0; n < 3000; n++) {
      final Outfit o = {};
      for (var i = 0; i < r.nextInt(9); i++) {
        final k = clothes.keys.elementAt(r.nextInt(clothes.length));
        putOn(o, '$k${r.nextInt(clothes[k]!.length) + 1}');
      }
      final l = layersOf(o).map((x) => x.$1).toList();
      expect(l.where((x) => 'duwpybk'.contains(x[0]) && x != 'girl').isNotEmpty, isTrue, reason: '$o');
      final bottom = l.any((x) => 'duwpyk'.contains(x[0])), top = l.any((x) => 'duwpyb'.contains(x[0]));
      expect(bottom && top, isTrue, reason: '$o -> $l');
      expect(l.where((x) => x == 'girl').length, 1);
      expect(l.where((x) => x[0] == 's').length, 1, reason: '$l');
      for (final x in l) {
        if (x != 'girl') expect(pictures.contains(x) || x.endsWith('0'), isTrue, reason: x);
      }
    }
  });

  testWidgets('the room is for girls only', (t) async {
    for (final girl in [true, false]) {
      final s = newStore(girl: girl)..openToday(true);
      await open(t, GamesScreen(key: UniqueKey()), store: s);
      expect(find.text('غرفتي'), girl ? findsOneWidget : findsNothing);
    }
    await close(t);
  });

  testWidgets('dressing her, a photo, and putting it on again from the album', (t) async {
    final room = await open(t, const RoomScreen(time: 0));
    await touch(t, pieceName('d1', true));
    expect(room.on['d'], '1');
    await touch(t, 'صورة للألبوم');
    await touch(t, pieceName('d1', true));
    expect(room.on['d'], isNull);
    await touch(t, 'ألبوم الصور');
    await touch(t, 'صورة ١');
    expect(room.on['d'], '1');
    await close(t);
  });

  testWidgets('combing', (t) async {
    final room = await open(t, const CombScreen());
    await rub(t, const Offset(.5, .42));
    await touch(t, pieceName('r2', true));
    await touch(t, 'هذه أجمل');
    expect(room.did('comb'), isTrue);
    expect(room.on['r'], '2');
    await close(t);
  });

  testWidgets('washing', (t) async {
    final room = await open(t, const WashScreen());
    for (final x in ['d2', 'b5', 'k2', 'd6', 'b2']) {
      await touch(t, x);
    }
    await touch(t, 'الصابون');
    await touch(t, 'الغسالة', wait: 3000);
    for (final x in ['d2', 'b5', 'k2', 'd6', 'b2']) {
      await touch(t, x);
    }
    await t.pump(const Duration(seconds: 1));
    await rub(t, const Offset(.5, .58));
    expect(room.did('wash'), isTrue);
    await close(t);
  });

  testWidgets('clothes for the weather', (t) async {
    for (var day = 0; day < 4; day++) {
      final room = await open(
        t,
        SkyScreen(key: UniqueKey()),
        store: newStore(girl: true, now: () => day1.add(Duration(days: day))),
      );
      for (final x in ['d6', 't1', 'l1', 'o2', 's5', 'g3', 'o1', 't2', 'f1', 'o3', 's6']) {
        if (!room.did('sky') && find.bySemanticsLabel(x).evaluate().isNotEmpty) await touch(t, x);
      }
      expect(room.did('sky'), isTrue);
    }
    await close(t);
  });

  testWidgets('a gift and tea for grandma', (t) async {
    var room = await open(t, const GrandmaGiftScreen());
    for (final x in ['عطر', 'perfume', '2', '1', 'أعطيها لجدتي']) {
      await touch(t, x);
    }
    expect(room.did('gift'), isTrue);
    room = await open(t, const TeaScreen());
    for (final x in ['الشاي', 'الشاي', 'السكر', 'النعناع', 'المعمول', 'قدميه لجدتي باليمين']) {
      await touch(t, x);
    }
    expect(room.did('tea'), isTrue);
    await close(t);
  });

  testWidgets('the rabbit, then the gift of the day', (t) async {
    final room = await open(t, const RabbitScreen());
    expect(room.todayPlay.$1, 'rab');
    for (final x in ['الجزرة', 'الماء', 'الفرشاة', 'الخس', 'السرير']) {
      await touch(t, x, wait: 1800);
    }
    expect(room.did('rab'), isTrue);
    await touch(t, 'افتحي هدية اليوم');
    await touch(t, 'افتحي الهدية', wait: 1200);
    expect(room.opened, 1);
    expect(room.giftDue, isFalse);
    await touch(t, 'البسيها الآن');
    expect(room.on['d'], '9');
    await close(t);
  });

  testWidgets('decorations stay', (t) async {
    final room = await open(t, const DecorScreen());
    await touch(t, 'lantern');
    await touch(t, 'moon');
    await touch(t, 'moon');
    await touch(t, 'تم');
    expect(room.did('deco'), isTrue);
    expect(room.decor.single.$1, 'lantern');
    await close(t);
  });

  testWidgets('sewing', (t) async {
    final room = await open(t, const SewScreen());
    final box = t.getRect(find.descendant(of: find.byType(DragTarget<String>), matching: find.byType(CustomPaint)).last);
    const shape = [
      Offset(50, 86),
      Offset(20, 58),
      Offset(12, 36),
      Offset(24, 20),
      Offset(40, 22),
      Offset(50, 34),
      Offset(60, 22),
      Offset(76, 20),
      Offset(88, 36),
      Offset(80, 58),
      Offset(50, 86),
    ];
    final g = await t.startGesture(box.topLeft + shape[0] / 100 * box.width);
    await g.moveBy(const Offset(20, -20));
    for (final p in shape) {
      await g.moveTo(box.topLeft + p / 100 * box.width);
      await t.pump(const Duration(milliseconds: 50));
    }
    await g.up();
    expect(room.did('sew'), isTrue);
    await close(t);
  });

  testWidgets('reading and cooking', (t) async {
    var room = await open(t, const ReadScreen());
    for (final x in ['صورة 1', 'صورة 3', 'صورة 2', 'صورة 3']) {
      await touch(t, x);
    }
    await t.pump(const Duration(seconds: 1));
    expect(room.did('read'), isTrue);
    room = await open(t, const CookScreen());
    for (final x in ['egg', 'flour', 'egg', 'milk', 'flour', 'flour']) {
      await touch(t, x);
    }
    for (var i = 0; i < 8; i++) {
      await touch(t, 'الوعاء');
    }
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(seconds: 1));
    await touch(t, 'cherry');
    final box = t.getRect(find.byType(DragTarget<String>));
    await t.tapAt(box.topLeft + Offset(box.width * .5, box.height * .5));
    await t.pump();
    await touch(t, 'الكعكة جاهزة');
    expect(room.did('cook'), isTrue);
    await close(t);
  });

  testWidgets('planting', (t) async {
    final room = await open(t, const PlantScreen());
    for (var i = 0; i < 13; i++) {
      await t.tap(find.byType(Draggable<String>));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(room.did('plant'), isTrue);
    expect(room.garden, [0]);
    await close(t);
  });

  testWidgets('swimming', (t) async {
    final room = await open(t, const SwimScreen());
    for (var i = 0; i < 2600 && !room.did('swim'); i++) {
      // swim to where the next starfish is
      final stars = find.descendant(of: find.byType(DragTarget<String>), matching: find.byWidgetPredicate((w) => w is Image && '${w.image}'.contains('ho-star')));
      final box = t.getRect(find.byType(DragTarget<String>));
      double low = 0;
      int? lane;
      for (final e in stars.evaluate()) {
        final c = t.getCenter(find.byWidget(e.widget));
        if (c.dy > low && c.dy < box.top + box.height * .8) {
          low = c.dy;
          lane = ((c.dx - box.left) / box.width * 3).floor();
        }
      }
      if (lane != null && i % 10 == 0) await t.tapAt(box.topLeft + Offset(box.width * (lane + .5) / 3, box.height * .6));
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(room.did('swim'), isTrue);
    await close(t);
  });

  testWidgets('a meal', (t) async {
    final room = await open(t, const MealScreen(1));
    await touch(t, 'الصابون');
    await touch(t, 'المنشفة');
    await touch(t, 'بسم الله');
    final food = t.widgetList<Draggable<String>>(find.byType(Draggable<String>)).map((d) => d.data!).toList();
    expect(food.length, 4);
    for (var i = 0; i < 6; i++) {
      final all = find.byType(Draggable<String>);
      await t.tap(all.at(i % all.evaluate().length));
      await t.pump(const Duration(milliseconds: 1200));
      await t.pump(const Duration(milliseconds: 300));
    }
    await touch(t, 'الحمد لله');
    expect(room.did('meal1'), isTrue);
    await close(t);
  });

  testWidgets('wudu, the prayer dress and the whole prayer', (t) async {
    final room = await open(t, const PrayTogether(0));
    Future<void> watch() async {
      for (var i = 0; i < 80 && find.bySemanticsLabel('تم').evaluate().isEmpty; i++) {
        await touch(t, 'التالي', wait: 300);
      }
      await touch(t, 'تم');
    }

    await touch(t, 'الوضوء');
    await watch();
    await touch(t, 'ثوب الصلاة');
    await touch(t, 'نصلي معا');
    await watch();
    expect(room.did('pray0'), isTrue);
    await close(t);
  });

  testWidgets('teeth, tidying and sleep', (t) async {
    var room = await open(t, const TeethScreen(0));
    await rub(t, const Offset(.5, .62));
    await touch(t, 'الماء');
    expect(room.did('teeth0'), isTrue);
    room = await open(t, const TidyScreen(), store: newStore(girl: true));
    for (var i = 0; i < 40 && !room.did('tidy'); i++) {
      await touch(t, ['التعليق', 'الرف', 'درج الحجاب', 'علبة الزينة', 'الأحذية'][i % 5]);
    }
    expect(room.did('tidy'), isTrue);
    expect(room.on['y'], '1');
    room = await open(t, const SleepScreen());
    await touch(t, 'باسمك اللهم أموت وأحيا');
    await touch(t, 'المصباح');
    expect(room.did('sleep'), isTrue);
    await close(t);
  });
}
