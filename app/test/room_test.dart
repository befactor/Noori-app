import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/widgets/decor.dart';
import 'package:rabee/core/clothes.dart';
import 'package:rabee/core/room.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/games.dart';
import 'package:rabee/screens/levels.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/screens/salah.dart';
import 'package:rabee/widgets/doll.dart';
import 'package:rabee/widgets/kid.dart';
import 'package:rabee/core/teacher.dart';
import 'package:rabee/screens/room.dart';
import 'package:rabee/screens/room_boy.dart';
import 'package:rabee/screens/room_cook.dart';
import 'package:rabee/screens/room_play.dart' hide CookScreen;

import 'helpers.dart';

/// The rules of the wardrobe, and every activity played to its happy end by touching what a child would touch.
void main() {
  final content = readContent();

  late SilentSound sound;
  bool said(String key) => sound.said.contains('assets/web/sara/${content.sara[roomLines[key]!]}.mp3');

  Future<Room> open(WidgetTester t, Widget w, {AppStore? store}) async {
    gameRandom = () => Random(3);
    sound = SilentSound(length: const Duration(milliseconds: 200));
    final s = store ?? newStore(girl: true, name: 'مريم');
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RabeeApp(store: s, content: content, sound: sound, home: w));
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

  Rect scene(WidgetTester t) => t.getRect(find.byWidgetPredicate((w) => w is DragTarget<String>).first);
  Finder thing(String id) => find.byWidgetPredicate((w) => w is Draggable<String> && w.data == id);

  /// Takes a thing from the tray and pulls it to a place of the scene, in parts of it; [work] moves it about there.
  Future<void> pull(WidgetTester t, String id, Offset to, {int work = 0, int wait = 500}) async {
    // it is held a little above the finger
    final r = scene(t), at = r.topLeft + Offset(r.width * to.dx, r.height * to.dy) + const Offset(0, 27), from = t.getCenter(thing(id));
    final g = await t.startGesture(from);
    for (var i = 1; i <= 8; i++) {
      await g.moveTo(Offset.lerp(from, at, i / 8)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < work; i++) {
      await g.moveTo(at + Offset(i.isEven ? 26 : -26, (i % 3) * 4));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await t.pump(Duration(milliseconds: wait));
    await t.pump(const Duration(milliseconds: 400));
  }

  /// Moves a finger over the scene through places given in parts of it.
  Future<void> draw(WidgetTester t, List<Offset> way, {int steps = 6}) async {
    final r = scene(t);
    Offset p(Offset o) => r.topLeft + Offset(r.width * o.dx, r.height * o.dy);
    final g = await t.startGesture(p(way.first));
    for (var k = 1; k < way.length; k++) {
      for (var i = 1; i <= steps; i++) {
        await g.moveTo(Offset.lerp(p(way[k - 1]), p(way[k]), i / steps)!);
        await t.pump(const Duration(milliseconds: 16));
      }
    }
    await g.up();
    await t.pump(const Duration(milliseconds: 100));
  }

  /// Moves a finger to and fro over a place of the scene.
  Future<void> rub(WidgetTester t, Offset at) async {
    final box = scene(t), p = box.topLeft + Offset(box.width * at.dx, box.height * at.dy);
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

  test('a top brings its own skirt, and the sets are complete', () {
    final Outfit o = {};
    putOn(o, 'b7');
    expect(o['k'], '7');
    putOn(o, 'b2');
    expect(o['k'], '2');
    putOn(o, 'k1');
    expect(o['b'], '2');
    // a skirt that is still in its gift is not put on
    putOn(o, 'b6', open: (x) => x != 'k6');
    expect(o['k'], '1');
    final room = Room(newStore(girl: true));
    expect(room.sets.length, 8, reason: 'the garden and winter sets wait for their gifts');
    room.on = {'d': '1', 'n': '2'};
    expect(room.toggleSet(0), isTrue);
    expect(room.on, {'n': '2', ...roomSets[0].$1});
    expect(room.toggleSet(0), isFalse);
    expect(room.on, {'n': '2'});
    // tops of satin and flowers are tucked under the skirt
    final l = layersOf(roomSets[0].$1).map((x) => x.$1).toList();
    expect(l.indexOf('b7') < l.indexOf('k7'), isTrue);
    expect(l.last, 'h7');
  });

  test('one gift a week, chosen; what was opened before stays', () {
    var now = DateTime(2027, 1, 5, 10); // a Tuesday
    final s = newStore(girl: true, now: () => now);
    s.roomData['gf'] = 2;
    s.roomData['gd'] = '2026-12-31';
    final room = Room(s);
    expect(room.open('d9') && room.open('t3'), isTrue);
    expect(room.giftDue, isTrue);
    expect(room.closed.take(3), ['o3', 'l2', 's6']);
    room.takeGift('l2');
    expect(room.open('l2') && !room.open('o3'), isTrue);
    expect(room.giftDue, isFalse);
    now = DateTime(2027, 1, 9, 10); // Saturday, the same week
    expect(room.giftDue, isFalse);
    now = DateTime(2027, 1, 10, 10); // Sunday
    expect(room.giftDue, isTrue);
    expect(room.closed.take(3), ['o3', 's6', 'r6']);
    expect(Room(newStore()).giftDue, isFalse, reason: 'boys have no wardrobe gifts');
  });

  test('every line of the room is recorded, and the words of the prayer come at their places', () {
    for (final l in roomLines.values) {
      expect(content.sara[l], greaterThan(154), reason: l);
    }
    for (final n in [2, 3, 4]) {
      final p = content.prayers[n]!;
      var takbir = 0, rising = 0;
      for (var i = 1; i < p.length; i++) {
        final w = prayerWord(p[i - 1].pose, p[i].pose);
        if (p[i].pose == 4) expect(w!.$1, 'سمع الله لمن حمده');
        if (p[i].pose == 8) expect(w, isNull);
        if (w?.$1 == 'الله أكبر') takbir++;
        if (w?.$1 == 'سمع الله لمن حمده') rising++;
      }
      expect(rising, n);
      // five in each rakah, one of them where the next rakah or the sitting begins; one more after the first tashahhud
      expect(takbir, n * 5 + (n > 2 ? 1 : 0), reason: 'rakahs: $n');
    }
  });

  test('the boys\' room is kept apart, and hers stays as it was', () {
    final s = newStore(girl: true);
    Room(s)
      ..on = {'d': '3'}
      ..mark('cook');
    s.setChild(name: 'سالم', girl: false);
    final his = Room(s);
    expect(his.on, isEmpty);
    expect(his.did('cook'), isFalse);
    his.wear('Bt5');
    expect(his.on, {'t': '5'});
    expect(boyLayers(his.on), ['s1', 'b5', 'h1', 't5']);
    expect(boyLayers({'t': '2', 'b': '5', 's': '2', 'h': '2'}, 'open'), ['s2', 'h2', 't2', 'f-open']);
    s.setChild(name: 'مريم', girl: true);
    expect(Room(s).on, {'d': '3'});
    expect(Room(s).did('cook'), isTrue);
  });

  test('the steps of the boys\' day', () {
    final room = Room(newStore()), keys = [for (final l in boyDay) ...l.map((x) => x.$1)];
    expect(keys.toSet().length, keys.length);
    expect(room.nextStep(0)!.$1, 'bwake');
    room
      ..mark('bwake')
      ..mark('bwash');
    expect(stepAfter(room, 'bwash')!.$1, 'teeth0');
    for (final x in boyDay[0]) {
      if (x.$1 != 'pray0') room.mark(x.$1);
    }
    expect(stepAfter(room, 'bschool')!.$1, 'pray0');
    room.mark('pray0');
    expect(stepAfter(room, 'pray0')!.$1, 'time:1');
    expect(stepAfter(room, 'bdress9'), isNull);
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

  const morning = ['أستيقظ', 'صلاة الفجر', 'أغسل وجهي', 'أسناني', 'ألبس', 'الفطور', 'حقيبتي', 'المدرسة'];

  test('the steps of the morning come in the same order for a girl and a boy', () {
    for (final girl in [true, false]) {
      final s = newStore(girl: girl), room = Room(s);
      expect([for (final x in room.day[0]) x.$3], morning);
      Room.now = 0;
      String? key = room.nextStep(0)!.$1;
      final went = <String>[];
      while (key != null && !key.startsWith('time:')) {
        went.add(room.day[0].firstWhere((x) => x.$1 == key).$3);
        room.mark(key);
        key = stepAfter(room, key, Room.now)?.$1;
      }
      expect(went, morning);
      expect(key, 'time:1');
      expect(room.day.length, 5);
      for (final l in room.day) {
        expect(l.map((x) => x.$1).toSet().length, l.length, reason: 'no step twice at one time');
        expect(l.any((x) => x.$1.startsWith('pray')), isTrue);
      }
    }
  });

  test('what she did before the new steps still counts', () {
    final s = newStore(girl: true), room = Room(s);
    for (final k in ['pray0', 'meal0', 'teeth0']) {
      room.mark(k);
    }
    expect(
      [
        for (final x in room.day[0])
          if (!room.did(x.$1)) x.$1,
      ],
      ['bwake', 'bwash', 'gwear0', 'bbag', 'bschool'],
    );
    // tea for grandma belongs to the evening, and on its day to the afternoon too
    expect(stepAfter(room, 'tea', 3)!.$1, 'gift');
    expect(suits({'u': '1', 'h': '1', 's': '3', 'g': '1'}, 0), isTrue);
    expect(suits({'u': '1', 'h': '1', 's': '3'}, 0), isFalse);
    expect(suits({'y': '2'}, 4) && !suits({'y': '2'}, 1) && !suits({'d': '1'}, 2), isTrue);
  });

  testWidgets('each has a room: hers and his', (t) async {
    for (final girl in [true, false]) {
      final s = newStore(girl: girl)..openToday(true);
      await open(t, GamesScreen(key: UniqueKey()), store: s);
      await touch(t, 'غرفتي');
      expect(find.byType(RoomScreen), findsOneWidget);
      // the same morning for both, each with their own figure and clothes
      expect([for (final x in t.widgetList<Press>(find.byType(Press))) x.label].where(morning.contains), morning);
      Room(s).mark('bwake');
      await open(t, RoomScreen(key: UniqueKey(), time: 0), store: s);
      expect(t.widget<Doll>(find.byType(Doll)).boy, !girl);
      await close(t);
    }
  });

  testWidgets('dressing her, a photo, and putting it on again from the album', (t) async {
    final s0 = newStore(girl: true, name: 'مريم'), room = await open(t, const WardrobeScreen(0), store: s0);
    // a ready set, pulled onto her
    final g = await t.startGesture(t.getCenter(thing('q0')));
    final to = scene(t).center;
    for (var i = 0; i < 8; i++) {
      await g.moveBy(const Offset(0, -20));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.moveTo(to);
    await t.pump();
    await g.up();
    await t.pump(const Duration(milliseconds: 500));
    expect(room.on, roomSets[0].$1);
    await touch(t, 'فساتين');
    await touch(t, pieceName('d1', true));
    expect(room.on['d'], '1');
    expect(room.on['k'], isNull);
    await touch(t, 'صورة للألبوم');
    await touch(t, pieceName('d1', true));
    expect(room.on['d'], isNull);
    expect(room.album.single.$1['d'], '1');
    // there is no apron to put on before cooking
    await touch(t, 'بلايز');
    await touch(t, pieceName('b8', true));
    expect(room.on['k'], '8');
    // with a head covering, shoes and a bag she is ready for school
    expect(find.text('أنا جاهزة'), findsNothing);
    room.on = {'u': '1', 'h': '1', 's': '3', 'g': '1'};
    await open(t, const RoomScreen(time: 0), store: s0);
    await touch(t, 'ألبس');
    await touch(t, 'أنا جاهزة');
    expect(room.did('gwear0'), isTrue);
    expect(find.byType(WardrobeScreen), findsNothing);
    expect(find.byType(RoomScreen), findsOneWidget);
    await touch(t, 'ألبوم الصور');
    await touch(t, 'صورة 1');
    expect(room.on['d'], '1');
    await close(t);
  });

  testWidgets('combing', (t) async {
    final room = await open(t, const CombScreen());
    await rub(t, const Offset(.5, .42));
    await touch(t, pieceName('r2', true));
    await touch(t, 'هذه أجمل');
    expect(said('comb'), isTrue);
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

  testWidgets('the rabbit, then the gift of the week', (t) async {
    final room = await open(t, const RabbitScreen());
    expect(room.todayPlay.$1, 'rab');
    for (final x in ['الجزرة', 'الماء', 'الفرشاة', 'الخس', 'السرير']) {
      await touch(t, x, wait: 1800);
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(room.did('rab'), isTrue);
    await touch(t, 'اختاري هدية الأسبوع');
    expect(said('box'), isTrue);
    await touch(t, pieceName('t3', true), wait: 1200);
    expect(room.open('t3'), isTrue);
    expect(room.open('d9'), isFalse);
    expect(room.giftDue, isFalse);
    await touch(t, 'البسيها الآن');
    expect(room.on['t'], '3');
    await close(t);
  });

  testWidgets('decorations stay, a matched set comes in one touch', (t) async {
    final room = await open(t, const DecorScreen());
    await touch(t, 'lantern');
    await touch(t, 'moon');
    await touch(t, 'ty-train');
    // the train stands where the moon stood
    await touch(t, 'تم');
    expect(room.did('deco'), isTrue);
    expect(room.decor, ['lantern', 'ty-train']);
    expect(room.decorSetId, isNull);
    await open(t, const DecorScreen(key: ValueKey(2)));
    await touch(t, 'ليلة القمر');
    await touch(t, 'تم');
    await close(t);
  });

  test('the set and its places are saved as the web app saves them', () {
    final s = newStore(), room = Room(s);
    room.decorate(['stars', 'moon'], 'moon');
    expect(s.roomData['dec'], [
      ['stars', 65.0, 24.0],
      ['moon', 74.0, 87.0],
    ]);
    expect(s.roomData['ds'], 'moon');
    expect(room.decor, ['stars', 'moon']);
    for (final boy in [true, false]) {
      for (final x in decorSets(boy)) {
        expect(x.$4.map((k) => decorPieces[k]!.$1).toSet().length, x.$4.length, reason: 'one piece at a place: ${x.$1}');
        expect((boy ? decorHis : decorHers).toSet().containsAll(x.$4), isTrue);
      }
    }
  });

  testWidgets('sewing', (t) async {
    final room = await open(t, const SewScreen());
    final box = t.getRect(
      find.descendant(of: find.byType(DragTarget<String>), matching: find.byWidgetPredicate((w) => w is CustomPaint && '${w.painter}'.contains('Sew'))),
    );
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

  testWidgets('reading', (t) async {
    final room = await open(t, const ReadScreen());
    for (final x in ['صورة 1', 'صورة 3', 'صورة 2', 'صورة 3']) {
      await touch(t, x);
    }
    await t.pump(const Duration(seconds: 1));
    expect(room.did('read'), isTrue);
    await close(t);
  });

  for (final girl in [true, false]) {
    final who = girl ? 'her' : 'him';
    AppStore store() => newStore(girl: girl);

    testWidgets('cooking with $who, by dragging', (t) async {
      final room = await open(t, const CookScreen(), store: store());
      // beside the bowl is good enough
      for (final x in ['egg', 'milk', 'flour', 'egg', 'butter']) {
        await pull(t, x, const Offset(.4, .7));
      }
      await t.pump(const Duration(seconds: 1));
      expect(thing('egg'), findsNothing);
      expect(said('cook0'), isTrue);
      double mixed() => t.widgetList<CustomPaint>(find.byType(CustomPaint)).map((c) => c.painter).whereType<BowlPainter>().single.mixed;
      expect(mixed(), 0);
      await draw(t, [for (var i = 0; i < 6; i++) Offset(i.isEven ? .3 : .7, .7)]);
      expect(mixed(), inInclusiveRange(.1, .9));
      await draw(t, [for (var i = 0; i < 40; i++) Offset(i.isEven ? .3 : .7, .7)]);
      expect(mixed(), 1);
      await t.pump(const Duration(milliseconds: 1200));
      await t.pump(const Duration(milliseconds: 500));
      await pull(t, 'bowl', const Offset(.5, .6));
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 400));
      }
      await pull(t, 'cherry', const Offset(.4, .45));
      List<Sprinkle> sugar() => t.widgetList<CustomPaint>(find.byType(CustomPaint)).map((c) => c.painter).whereType<SprinklePainter>().single.sugar;
      expect(sugar(), isEmpty);
      await pull(t, 'sprinkles', const Offset(.65, .42), work: 6);
      // small pieces around where it was let go, and no jar on the cake
      expect(sugar().length, greaterThan(25));
      expect(sugar().where((x) => x.at.dx > .35).length, sugar().length);
      expect(
        find.descendant(of: find.byType(DragTarget<String>), matching: find.byWidgetPredicate((w) => w is Image && '${w.image}'.contains('ho-sprinkles'))),
        findsNothing,
      );
      await touch(t, 'الفراولة');
      await touch(t, 'الكعكة جاهزة!');
      expect(room.did('cook'), isTrue);
      expect(said('cook1') && said('cook2') && said('cook4'), isTrue);
      await close(t);
    });

    testWidgets('planting with $who: each tool does its work', (t) async {
      final room = await open(t, const PlantScreen(), store: store());
      // the wrong tool changes nothing
      await pull(t, 'can', const Offset(.5, .66), work: 20);
      for (final (i, x) in ['spade', 'seeds', 'spade', 'can', 'sun'].indexed) {
        await t.pump(const Duration(milliseconds: 500));
        expect(said('plant$i'), isTrue, reason: '$i');
        await pull(t, x, x == 'sun' ? const Offset(.8, .25) : const Offset(.5, .66), work: x == 'sun' ? 0 : 60, wait: 900);
        await t.pump(const Duration(milliseconds: 400));
      }
      for (var i = 0; i < 40 && !room.did('plant'); i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(room.did('plant'), isTrue);
      expect(room.garden, [0]);
      await close(t);
    });

    testWidgets('planting with $who by touching only', (t) async {
      final room = await open(t, const PlantScreen(), store: store());
      for (final x in ['المجرفة', 'البذور', 'المجرفة', 'الماء', 'الشمس']) {
        await touch(t, x);
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }
      expect(room.did('plant'), isTrue);
      await close(t);
    });

    testWidgets('swimming with $who, following the finger', (t) async {
      final room = await open(t, const SwimScreen(), store: store());
      final stars = find.descendant(
        of: find.byType(DragTarget<String>),
        matching: find.byWidgetPredicate((w) => w is Image && '${w.image}'.contains('ho-star')),
      );
      final box = scene(t), g = await t.startGesture(box.center);
      for (var i = 0; i < 2600 && !room.did('swim'); i++) {
        double low = 0;
        double? x;
        for (final e in stars.evaluate()) {
          final c = t.getCenter(find.byWidget(e.widget));
          if (c.dy > low && c.dy < box.top + box.height * .9) {
            low = c.dy;
            x = c.dx;
          }
        }
        if (x != null) await g.moveTo(Offset(x, box.top + box.height * .8));
        await t.pump(const Duration(milliseconds: 40));
      }
      await g.up();
      expect(room.did('swim'), isTrue);
      expect(said('swim'), isTrue);
      await close(t);
    });

    testWidgets('tidying with $who, on the wardrobe itself', (t) async {
      final s = store(), again = Room(s);
      if (girl) again.on = {'d': '2', 'r': '3', 's': '1'};
      await open(t, const TidyScreen(), store: s);
      List<String> tray() => [for (final d in t.widgetList<Draggable<String>>(find.byType(Draggable<String>))) d.data!];
      final z = scene(t), closet = t.getRect(find.byWidgetPredicate((w) => w is Image && '${w.image}'.contains('-closet')).first);
      Offset place(double x, double y) =>
          Offset((closet.left + closet.width * x / 100 - z.left) / z.width, (closet.top + closet.height * y / 100 - z.top) / z.height);
      Offset home(String x) => switch (x.startsWith('B') ? const {'t': 'd', 'b': 'b', 's': 's', 'h': 'h'}[x[1]]! : x[0]) {
        '!' => const Offset(.85, .9),
        'd' || 'k' || 'u' || 'p' => place(38, 40),
        'b' => place(65, 40),
        'h' => place(36, 81),
        's' || 'g' => place(38, 65),
        _ => place(64, 81),
      };
      // a toy does not belong in the wardrobe
      final toy = tray().firstWhere((x) => x[0] == '!');
      await pull(t, toy, place(38, 40));
      await t.pump(const Duration(seconds: 2));
      expect(tray(), contains(toy));
      for (var i = 0; i < 12 && !again.did('closet'); i++) {
        final x = tray().first;
        await pull(t, x, home(x));
        expect(again.did('closet') || !tray().contains(x), isTrue, reason: x);
        await t.pump(const Duration(milliseconds: 600));
      }
      expect(again.did('closet'), isTrue);
      expect(again.on['y'], girl ? '1' : null);
      expect(said('closet'), isTrue);
      await close(t);
    });
  }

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
    expect(['meal0', 'meal0b', 'meal1', 'meal2', 'meal3'].every(said), isTrue);
    await close(t);
  });

  for (final girl in [true, false]) {
    testWidgets('the prayer is one step and ends by itself, ${girl ? 'hers' : 'his'}', (t) async {
      final room = await open(t, const PrayTogether(0), store: newStore(girl: girl)), who = girl ? 'g' : 'b';
      String pose() => '${t.widgetList<Image>(find.byType(Image)).map((i) => '${i.image}').where((x) => x.contains('/ps-')).lastOrNull}';
      expect(said('pray0'), isTrue);
      expect(find.text('حان وقت صلاة الفجر'), findsOneWidget);
      expect(find.byType(Draggable<String>), findsNothing);
      await t.tap(find.bySemanticsLabel('هيا نصلي'));
      await t.pump();
      for (var i = 1; i <= 7; i++) {
        expect(pose(), contains('ps-$i-$who'));
        expect(find.text('نصلي الفجر في وقتها'), findsOneWidget);
        expect(room.did('pray0'), isFalse);
        await t.pump(const Duration(milliseconds: 1250));
      }
      expect(room.did('pray0'), isTrue);
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('تقبل الله صلاتك!'), findsOneWidget);
      expect(find.text('صليت الفجر في وقتها'), findsOneWidget);
      expect(sound.said.last, 'assets/web/teacher.mp3@64.15', reason: 'may Allah accept your prayer');
      await close(t);
    });
  }

  testWidgets('teeth and sleep', (t) async {
    var room = await open(t, const TeethScreen(0));
    await rub(t, const Offset(.5, .62));
    await touch(t, 'الماء', wait: 1200);
    expect(room.did('teeth0'), isTrue);
    expect(said('teeth0') && said('teeth1'), isTrue);
    room = await open(t, const SleepScreen());
    await touch(t, 'باسمك اللهم أموت وأحيا');
    await touch(t, 'المصباح');
    expect(room.did('sleep'), isTrue);
    expect(['sleep0', 'sleep1', 'sleep2'].every(said), isTrue);
    await close(t);
  });

  testWidgets('the whole prayer to watch goes on by itself, and in English its words are still said', (t) async {
    await open(t, const SalahScreen(), store: newStore(girl: true, lang: 'en'));
    await touch(t, 'Fajr');
    for (var i = 0; i < 1200 && find.bySemanticsLabel('Adhkar after the prayer').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 250));
    }
    expect(sound.said.where((x) => x.endsWith('/${content.sara[roomLines['takbir']!]}.mp3')).length, 11, reason: 'the opening one and ten between the steps');
    expect(sound.said.where((x) => x.endsWith('/${content.sara['سمع الله لمن حمده، ربنا ولك الحمد']}.mp3')).length, 2);
    await close(t);
  });

  testWidgets('wudu and prayer are taught in five numbered steps', (t) async {
    await open(t, const SalahScreen());
    final names = ['الوضوء خطوة بخطوة', 'أرتب خطوات الوضوء', 'أرتب خطوات الصلاة', 'ماذا نقول في كل خطوة؟', 'أشاهد الصلاة كاملة'];
    final tops = [for (final x in names) t.getCenter(find.text(x)).dy];
    expect(tops, [...tops]..sort());
    expect(find.text('أتعلم الوضوء والصلاة'), findsOneWidget);
    await touch(t, names[0]);
    expect(find.byType(WatchScreen), findsOneWidget);
    expect(sound.played.contains(Fx.water), isFalse);
    await t.pump(const Duration(seconds: 1));
    expect(sound.played, contains(Fx.water));
    await close(t);
    await open(t, SalahScreen(key: UniqueKey()));
    await touch(t, names[1]);
    expect(find.byType(LevelMap), findsOneWidget);
    await close(t);
  });

  testWidgets('a girl\'s morning: she wakes, washes and goes to school with her own figure', (t) async {
    final s = newStore(girl: true, name: 'مريم');
    Room(s).on = {'d': '2', 'h': '4', 's': '2', 'y': '2'};
    final room = await open(t, const RoomScreen(time: 0), store: s);
    Future<void> hers() async {
      for (final d in t.widgetList<Doll>(find.byType(Doll))) {
        expect(d.boy, isFalse);
      }
    }

    await touch(t, 'أستيقظ');
    await pull(t, 'sun', const Offset(.85, .15));
    expect(t.widget<Doll>(find.byType(Doll)).face, 'joy');
    await touch(t, 'الحمد لله');
    expect(find.text('استيقظت نشيطة وحمدت الله'), findsOneWidget);
    expect(room.on, {'y': '2'}, reason: 'a new day begins in the pyjamas she chose');
    await touch(t, 'صلاة الفجر');
    await touch(t, 'هيا نصلي');
    for (var i = 0; i < 20 && !room.did('pray0'); i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    await t.pump(const Duration(milliseconds: 500));
    await touch(t, 'أغسل وجهي');
    await pull(t, 'w', const Offset(.5, .5), wait: 1200);
    expect(sound.played, contains(Fx.water));
    await hers();
    await rub(t, const Offset(.5, .56));
    expect(sound.played, contains(Fx.soap));
    await touch(t, 'الماء', wait: 1200);
    await rub(t, const Offset(.5, .56));
    await rub(t, const Offset(.5, .34));
    expect(sound.played, contains(Fx.brush));
    expect(find.text('غسلت وجهها ومشطت شعرها. النظافة جميلة'), findsOneWidget);
    await touch(t, 'أسناني');
    await rub(t, const Offset(.5, .62));
    await touch(t, 'الماء', wait: 1200);
    await touch(t, 'ألبس');
    expect(find.byType(WardrobeScreen), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    expect(room.did('gwear0'), isFalse, reason: 'pyjamas are not for school');
    await touch(t, 'حقيبتي');
    for (final x in ['0', '2', '3', '5', '7']) {
      await pull(t, x, const Offset(.5, .6));
    }
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('جهزت حقيبتها بنفسها ولم تنس شيئا'), findsOneWidget);
    await touch(t, 'المدرسة');
    await touch(t, 'بسم الله، توكلت على الله');
    expect(find.text('اسحبي البنت على الطريق إلى المدرسة'), findsOneWidget);
    expect(t.widget<Doll>(find.byType(Doll)).on, {'u': '1', 'h': '1', 's': '3', 'g': '1'});
    await draw(t, const [Offset(.52, .9), Offset(.55, .7), Offset(.4, .5), Offset(.32, .36)], steps: 30);
    await t.pump(const Duration(milliseconds: 1000));
    expect(room.did('bschool'), isTrue);
    expect(find.text('خرجت مبكرة ووصلت إلى المدرسة في الموعد'), findsOneWidget);
    await close(t);
  });

  testWidgets('her activity of the day: from the afternoon to the next step', (t) async {
    final s = newStore(girl: true), room = await open(t, const RoomScreen(time: 2), store: s);
    expect(room.todayPlay.$1, 'rab');
    await touch(t, 'نشاطي');
    expect(find.byType(PlaysScreen), findsOneWidget);
    await touch(t, 'أرنبي الصغير');
    for (final x in ['الجزرة', 'الماء', 'الفرشاة', 'الخس', 'السرير']) {
      await touch(t, x, wait: 1800);
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(room.did('rab'), isTrue);
    await touch(t, 'وجبة خفيفة', wait: 1200);
    expect(find.byType(MealScreen), findsOneWidget);
    expect(find.byType(PlaysScreen), findsNothing);
    await close(t);
  });

  testWidgets('a boy\'s morning, from bed to school, each step leading to the next', (t) async {
    final room = await open(t, const RoomScreen(time: 0), store: newStore());
    await touch(t, 'أستيقظ');
    await pull(t, 'sun', const Offset(.85, .15));
    await touch(t, 'الحمد لله');
    expect(room.did('bwake'), isTrue);
    // the prayer is tried elsewhere
    room.mark('pray0');
    await t.pump();
    await touch(t, 'غرفتي');
    await touch(t, 'أغسل وجهي');
    await pull(t, 'w', const Offset(.5, .5), wait: 1200);
    await rub(t, const Offset(.5, .56));
    await touch(t, 'الماء', wait: 1200);
    await rub(t, const Offset(.5, .56));
    await rub(t, const Offset(.5, .34));
    expect(room.did('bwash'), isTrue);
    expect(['wake', 'soap', 'dry', 'comb'].every(said), isTrue);
    await touch(t, 'أسناني');
    await rub(t, const Offset(.5, .65));
    await touch(t, 'الماء', wait: 1200);
    await touch(t, 'ألبس');
    // pyjamas are not for school, and a new day begins in them
    expect(room.on, {'t': '1', 'b': '1', 's': '1', 'h': '1'});
    await pull(t, 'Bt1', const Offset(.5, .45));
    expect(room.on['t'], '1');
    expect(find.bySemanticsLabel('الفطور'), findsNothing);
    for (final x in ['Bt3', 'Bb3', 'Bs3']) {
      await pull(t, x, const Offset(.5, .5));
    }
    expect(room.on, {'t': '3', 'b': '3', 's': '3', 'h': '1'});
    await touch(t, 'الفطور');
    for (final x in ['الصابون', 'المنشفة', 'بسم الله']) {
      await touch(t, x);
    }
    for (var i = 0; i < 6; i++) {
      await pull(t, '${i % 3}', const Offset(.5, .6), wait: 1500);
    }
    await touch(t, 'الحمد لله');
    expect(room.did('meal0'), isTrue);
    await touch(t, 'حقيبتي');
    // the toy car stays at home
    await pull(t, '1', const Offset(.5, .6));
    expect(thing('1'), findsOneWidget);
    for (final x in ['0', '2', '3', '5', '7']) {
      await pull(t, x, const Offset(.5, .6));
    }
    await t.pump(const Duration(milliseconds: 600));
    expect(room.did('bbag'), isTrue);
    await touch(t, 'المدرسة');
    await touch(t, 'بسم الله، توكلت على الله');
    await draw(t, const [Offset(.52, .9), Offset(.55, .7), Offset(.4, .5), Offset(.32, .36)], steps: 30);
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 400));
    expect(room.did('bschool'), isTrue);
    expect(['dress', 'bag', 'dua', 'school'].every(said), isTrue);
    // the morning is done: noon comes next
    await touch(t, 'الظهر');
    expect(find.text('الخطوة التالية: ملابس البيت'), findsOneWidget);
    await close(t);
  });

  testWidgets('football, and his own choice of clothes', (t) async {
    var room = await open(t, const BallScreen(), store: newStore());
    for (var i = 0; i < 9 && !room.did('bball'); i++) {
      // the first goes beside the goal
      await draw(t, [const Offset(.5, .84), Offset(i == 0 ? .95 : .5, .5)]);
      await t.pump(const Duration(milliseconds: 700));
      await t.pump(const Duration(milliseconds: 900));
      if (i == 0) expect(find.textContaining('0 / 5'), findsOneWidget);
    }
    expect(room.did('bball'), isTrue);
    expect(said('ball'), isTrue);
    room = await open(t, const DressScreen(9), store: newStore());
    await pull(t, 'Bt2', const Offset(.5, .5));
    expect(room.on['t'], '2');
    await touch(t, 'أحذية');
    await touch(t, 'Bs2');
    await touch(t, 'الرأس');
    await touch(t, 'Bh2');
    expect(room.on, {'t': '2', 's': '2', 'h': '2'});
    await close(t);
  });
}
