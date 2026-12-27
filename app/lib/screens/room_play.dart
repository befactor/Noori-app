import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/room.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/doll.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'play.dart' show gameRandom;
import 'room.dart';
import 'salah.dart';
import 'sports.dart' show starPath;
import 'stories.dart';

/// A thing in the tray below the scene: it is dragged onto the scene, or only touched.
class Thing {
  const Thing(this.id, {this.picture, this.piece, this.label = '', this.off = false, this.gone = false, this.scale = 1});
  final String id, label;
  final String? picture, piece;

  /// Not yet its turn, or already used.
  final bool off, gone;
  final double scale;
  Widget get view => piece != null ? Piece(piece!) : Image.asset(img(picture!));
}

/// Something to rub over a place: brushing, combing, ironing.
class Rub {
  const Rub(this.tool, this.at, this.radius, this.need);
  final String tool;

  /// The place in parts of the scene, its radius in parts of the scene's width, and how much rubbing it takes.
  final Offset at;
  final double radius, need;
}

/// What all activities of the room share: a scene, what she says, a tray of things, and a happy end.
abstract class PlayState<T extends StatefulWidget> extends State<T> {
  late final App app = App.read(context);
  late final Room room = Room(app.store);
  final Random r = gameRandom();

  /// The name it is remembered by.
  String get id;
  String get title;
  String get says;

  /// The kind words at the end.
  String get praise;
  int get time => 2;
  int step = 0;
  bool over = false;
  String? _talk;
  double _rubbed = 0;
  Offset? _tool;
  bool near = false;
  int _run = 0;

  void init() {}
  List<Widget> stage(Size z);
  List<Thing> get things => const [];
  Widget? get tray => null;
  Rub? get rub => null;
  void use(String thing) {}
  void rubDone() {}
  void rubbing(double part) {}
  bool get again => true;
  Widget? get background => null;

  String t(String ar, String en) => app.t(ar, en);

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  void dispose() {
    app.sound.stop();
    super.dispose();
  }

  void talk(String s) => setState(() => _talk = s);

  void next([int by = 1]) => setState(() {
    step += by;
    _talk = null;
    _rubbed = 0;
    _tool = null;
  });

  void later(int ms, VoidCallback f) {
    final my = _run;
    Timer(Duration(milliseconds: ms), () {
      if (mounted && my == _run && !over) f();
    });
  }

  void win() {
    if (over) return;
    room.mark(id);
    app.sound.fx(Fx.clap);
    app.teacher.praise();
    setState(() {
      over = true;
      _talk = null;
    });
  }

  void _restart() => setState(() {
    _run++;
    over = false;
    step = 0;
    _talk = null;
    _rubbed = 0;
    _tool = null;
    init();
  });

  /// The girl close up: only the upper half of her is seen.
  Widget big(Size z, {Outfit? on, String face = ''}) => Positioned(
    left: z.width / 2 - z.height * 2.1 / 3,
    top: z.height * .06,
    height: z.height * 2.1,
    child: Doll(on ?? indoors, face: face),
  );

  /// Where her mouth is when she is seen close up.
  Offset get mouth => const Offset(.5, .06 + 2.1 * .268);

  Widget whole(Size z, {Outfit? on, String face = '', double x = .5, double height = .84}) => Positioned(
    left: z.width * x - z.height * height / 3,
    bottom: z.height * .01,
    height: z.height * height,
    child: Doll(on ?? indoors, face: face),
  );

  /// No bag, hat, coat or scarf in the house.
  Outfit get indoors => {...room.on}..removeWhere((k, _) => 'gtof'.contains(k));

  Widget center(Size z, String picture, {double size = .56, double y = .56}) {
    final s = min(z.width, z.height) * size;
    return Positioned(left: (z.width - s) / 2, top: z.height * y - s / 2, width: s, height: s, child: Image.asset(img(picture)));
  }

  @override
  Widget build(BuildContext context) {
    App.of(context);
    final short = isShort(context), rb = over ? null : rub, list = over ? const <Thing>[] : things;
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 700,
            child: Column(
              children: [
                TopBar(title: title),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: LayoutBuilder(
                        builder: (_, c) {
                          final z = c.biggest;
                          return DragTarget<String>(
                            onWillAcceptWithDetails: (_) {
                              if (!near) setState(() => near = true);
                              return true;
                            },
                            onLeave: (_) => setState(() => near = false),
                            onAcceptWithDetails: (d) {
                              near = false;
                              use(d.data);
                            },
                            builder: (_, _, _) => GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: rb == null ? null : (d) => _move(d.localPosition, 20, rb, z),
                              onPanUpdate: rb == null ? null : (d) => _move(d.localPosition, d.delta.distance, rb, z),
                              child: Stack(
                                children: [
                                  Positioned.fill(child: background ?? Image.asset(img(roomPicture(time)), fit: BoxFit.cover, gaplessPlayback: true)),
                                  ...stage(z),
                                  if (rb != null)
                                    () {
                                      final s = z.width * .24, at = _tool ?? Offset(rb.at.dx * z.width + z.width * .2, rb.at.dy * z.height + z.height * .1);
                                      return Positioned(
                                        left: at.dx - s * .3,
                                        top: at.dy - s * .3,
                                        width: s,
                                        height: s,
                                        child: IgnorePointer(child: _tool == null ? Floaty(amount: 12, child: Image.asset(img(rb.tool))) : Image.asset(img(rb.tool))),
                                      );
                                    }(),
                                  Positioned(top: 8, left: 14, right: 14, child: Bubble(_talk ?? says)),
                                  if (over) Positioned(left: 10, right: 10, bottom: 10, child: _end(short)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (!over)
                  SizedBox(
                    height: short ? 96 : 128,
                    child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 8), child: rb != null ? _bar() : tray ?? _things(list)),
                  )
                else
                  SizedBox(height: short ? 8 : 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _move(Offset p, double d, Rub rb, Size z) {
    final at = Offset(rb.at.dx * z.width, rb.at.dy * z.height), before = _rubbed;
    setState(() {
      _tool = p;
      if ((p - at).distance < rb.radius * z.width) _rubbed += min(d, 40) / z.width;
    });
    if ((_rubbed * 2).floor() > (before * 2).floor()) app.sound.fx(Fx.splash);
    rubbing((_rubbed / rb.need).clamp(0, 1));
    if (before < rb.need && _rubbed >= rb.need) rubDone();
  }

  Widget _bar() => Row(
    children: [
      Image.asset(img(rub!.tool), width: 54),
      const SizedBox(width: 8),
      Expanded(child: _progress((_rubbed / rub!.need).clamp(0, 1))),
      const SizedBox(width: 8),
      Image.asset(img('r/ui-check'), width: 44),
    ],
  );

  Widget _progress(double v) => Center(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(value: v, minHeight: 30, color: good, backgroundColor: Colors.white),
    ),
  );

  Widget _things(List<Thing> l) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final x in l)
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: _thing(x)),
          ),
        ),
    ],
  );

  Widget _thing(Thing x) {
    final view = AnimatedScale(scale: x.scale, duration: const Duration(milliseconds: 250), child: x.view);
    final box = Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Expanded(child: Center(child: view)),
          if (x.label.isNotEmpty)
            SizedBox(
              height: 24,
              child: FitText(x.label, lines: 1, max: 16, min: 6, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
            ),
        ],
      ),
    );
    if (x.off || x.gone) {
      return Opacity(
        opacity: x.gone ? .18 : .45,
        child: IgnorePointer(child: box),
      );
    }
    return Draggable<String>(
      data: x.id,
      maxSimultaneousDrags: 1,
      onDragStarted: () => app.sound.fx(Fx.tap),
      feedback: SizedBox(width: 96, height: 96, child: x.view),
      childWhenDragging: Opacity(opacity: .3, child: box),
      child: Press(label: x.label.isEmpty ? x.id : x.label, onTap: () => use(x.id), child: box),
    );
  }

  Widget _end(bool short) {
    final gift = room.todayPlay.$1 == id && room.giftDue;
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            praise,
            textAlign: TextAlign.center,
            style: disp(short ? 17 : 20, w: FontWeight.w600, h: 1.35),
          ),
          const SizedBox(height: 8),
          if (gift) ...[
            BigButton(
              text: t('افتحي هدية اليوم', 'Open today\'s gift'),
              picture: 'r/ui-gift',
              height: short ? 54 : 66,
              onTap: () => Navigator.pushReplacement(context, rise<void>(const GiftBoxScreen())),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              if (again)
                Expanded(
                  child: BigButton(text: t('مرة أخرى', 'Again'), height: short ? 48 : 58, color: const Color(0xFF4C3FB8), onTap: _restart),
                ),
              if (again) const SizedBox(width: 10),
              Expanded(
                child: BigButton(text: t('غرفتي', 'My room'), height: short ? 48 : 58, onTap: () => Navigator.pop(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// One large button in the place of the tray.
  Widget one(String text, VoidCallback f, {String picture = 'r/ui-check'}) => Center(
    child: BigButton(text: text, picture: picture, height: isShort(context) ? 60 : 76, onTap: f),
  );
}

// ---------------------------------------------------------------- the list of activities

class PlaysScreen extends StatefulWidget {
  const PlaysScreen({super.key});
  @override
  State<PlaysScreen> createState() => _PlaysState();
}

Widget roomPlay(String key) => switch (key) {
  'comb' => const CombScreen(),
  'wash' => const WashScreen(),
  'sky' => const SkyScreen(),
  'gift' => const GrandmaGiftScreen(),
  'tea' => const TeaScreen(),
  'rab' => const RabbitScreen(),
  'deco' => const DecorScreen(),
  'sew' => const SewScreen(),
  'read' => const ReadScreen(),
  'cook' => const CookScreen(),
  'plant' => const PlantScreen(),
  _ => const SwimScreen(),
};

class _PlaysState extends State<PlaysScreen> {
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, room = Room(app.store), today = room.todayPlay, short = isShort(context);
    final rest = [...roomPlays.where((x) => x != today), ...roomHobbies];
    void open(String k) => Navigator.push(context, rise<void>(roomPlay(k))).then((_) {
      if (mounted) setState(() {});
    });
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(title: t('نشاطي', 'My activities')),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  child: Pulse(
                    on: !room.did(today.$1),
                    child: Press(
                      label: t(today.$2, today.$3),
                      onTap: () => open(today.$1),
                      child: Container(
                        height: short ? 92 : 122,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: app.world.acc,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white, width: 5),
                          boxShadow: [BoxShadow(color: ink.withValues(alpha: .15), blurRadius: 12, offset: const Offset(0, 5))],
                        ),
                        child: Row(
                          children: [
                            Image.asset(img(today.$4), width: short ? 72 : 96),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(t('نشاط اليوم', 'Today\'s activity'), style: disp(16, w: FontWeight.w600)),
                                  Expanded(child: FitText(t(today.$2, today.$3), lines: 1, max: 28, min: 12, style: (z) => disp(z))),
                                ],
                              ),
                            ),
                            if (room.did(today.$1))
                              Image.asset(img('r/ui-check'), width: 44)
                            else if (room.giftDue)
                              Floaty(amount: 3, child: Image.asset(img('r/ui-gift'), width: short ? 54 : 70)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Pages(
                    count: rest.length,
                    tile: short ? const Size(80, 84) : const Size(92, 110),
                    maxCols: 4,
                    tall: 1.4,
                    item: (_, i) {
                      final x = rest[i];
                      return Press(
                        label: t(x.$2, x.$3),
                        onTap: () => open(x.$1),
                        child: Panel(
                          padding: const EdgeInsets.fromLTRB(5, 8, 5, 2),
                          radius: 24,
                          edge: room.did(x.$1) ? good : null,
                          child: Column(
                            children: [
                              Expanded(child: Image.asset(img(x.$4))),
                              SizedBox(
                                height: 34,
                                child: FitText(t(x.$2, x.$3), lines: 2, max: 16, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.1)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- meals, prayer, teeth, sleep

const _foods = {
  'r/dy-egg': ('البيض', 'Egg'),
  'r/dy-manousheh': ('الزعتر', 'Manousheh'),
  'r/dy-cheese': ('الجبن', 'Cheese'),
  'r/dy-yoghurt': ('اللبن', 'Yoghurt'),
  'r/dy-sandwich': ('الشطيرة', 'Sandwich'),
  'r/dy-salad': ('السلطة', 'Salad'),
  'r/dy-maamoul': ('المعمول', 'Maamoul'),
  'r/dy-dates': ('التمر', 'Dates'),
  'r/rt-lunch': ('الأرز', 'Rice'),
  'r/rt-dinner': ('الشوربة', 'Soup'),
  'g/apple': ('التفاح', 'Apple'),
  'g/banana': ('الموز', 'Banana'),
  'g/grapes': ('العنب', 'Grapes'),
  'g/orange': ('البرتقال', 'Orange'),
  'g/strawberry': ('الفراولة', 'Strawberry'),
  'r/dy-water': ('الماء', 'Water'),
  'r/dy-milk': ('الحليب', 'Milk'),
  'r/dy-juice': ('العصير', 'Juice'),
};

class MealScreen extends StatefulWidget {
  const MealScreen(this.meal, {super.key});
  final int meal;
  @override
  State<MealScreen> createState() => _MealState();
}

/// Wash hands, Bismillah, bite by bite, Alhamdulillah.
class _MealState extends PlayState<MealScreen> {
  late final _m = roomMeals[widget.meal];
  late List<String> _food;
  late List<int> _bites;
  bool _chew = false;
  static const _yum = [('لذيذ!', 'Yummy!'), ('شكرا لك!', 'Thank you!'), ('أحب هذا الطعام!', 'I love this!'), ('لقمة أخرى من فضلك!', 'One more bite, please!')];

  @override
  String get id => 'meal${widget.meal}';
  @override
  int get time => widget.meal;
  @override
  String get title => t(_m.$1, _m.$2);
  @override
  void init() {
    final n = app.store.dayNumber;
    _food = [for (var i = 0; i < 3; i++) _m.$3[(n + i) % _m.$3.length], _m.$4];
    _bites = [0, 0, 0, 0];
    _chew = false;
  }

  int get _all => _bites.fold(0, (a, b) => a + b);
  @override
  String get says => over
      ? t('شبعت، الحمد لله!', 'I am full, alhamdulillah!')
      : switch (step) {
          0 => t('نغسل يديها بالصابون', 'Wash her hands with soap'),
          1 => t('ثم نجفف يديها', 'Then dry them'),
          2 => t('ماذا نقول قبل الأكل؟', 'What do we say before we eat?'),
          _ => t('أطعميها لقمة لقمة', 'Feed her bite by bite'),
        };
  @override
  String get praise => t('أكلت طعاما طيبا، وقالت: الحمد لله', 'She ate well and said alhamdulillah');

  @override
  List<Widget> stage(Size z) => [
    big(
      z,
      face: over
          ? 'joy'
          : _chew
          ? 'chew'
          : near && step == 3
          ? 'open'
          : '',
    ),
  ];
  @override
  List<Thing> get things => step < 2
      ? [
          Thing('soap', picture: 'r/dy-soap', label: t('الصابون', 'Soap'), off: step == 1),
          Thing('towel', picture: 'r/dy-towel', label: t('المنشفة', 'Towel'), off: step == 0),
        ]
      : [
          for (final (i, f) in _food.indexed)
            Thing('$i', picture: f, label: t(_foods[f]!.$1, _foods[f]!.$2), off: _chew, gone: _bites[i] >= 3, scale: 1 - .16 * _bites[i]),
        ];
  @override
  Widget? get tray => step == 2
      ? one(t('بسم الله', 'Bismillah'), next, picture: 'r/hb-dua')
      : step == 3 && _all >= 6 && !_chew
      ? Row(
          children: [
            Expanded(flex: 3, child: _things(things)),
            const SizedBox(width: 6),
            Expanded(flex: 2, child: one(t('الحمد لله', 'Alhamdulillah'), win, picture: 'r/hb-dua')),
          ],
        )
      : null;

  @override
  void use(String thing) {
    if (step < 2) {
      app.sound.fx(Fx.splash);
      return next();
    }
    if (_chew) return;
    final i = int.parse(thing);
    app.sound.fx(i == 3 ? Fx.drop : Fx.pop);
    setState(() {
      _bites[i]++;
      _chew = true;
    });
    final y = _yum[_all % _yum.length];
    talk(i == 3 ? t('نشرب على ثلاث مرات', 'We drink in three sips') : t(y.$1, y.$2));
    later(1100, () {
      setState(() => _chew = false);
      if (_all == 12) win();
    });
  }
}

class PrayTogether extends StatefulWidget {
  const PrayTogether(this.time, {super.key});
  final int time;
  @override
  State<PrayTogether> createState() => _PrayTogetherState();
}

/// Wudu, the prayer dress, and the whole prayer. Her clothes stay as they were afterwards.
class _PrayTogetherState extends PlayState<PrayTogether> {
  late final _p = roomPrayers[widget.time];
  @override
  String get id => 'pray${widget.time}';
  @override
  int get time => widget.time;
  @override
  bool get again => false;
  @override
  String get title => t(_p.$1, _p.$2);
  @override
  String get says => over
      ? t('تقبل الله صلاتك!', 'May Allah accept your prayer!')
      : switch (step) {
          0 => t('نبدأ بالوضوء', 'We start with wudu'),
          1 => t('والآن ثوب الصلاة', 'Now the prayer dress'),
          _ => t('هيا نقف باتجاه القبلة ونصلي', 'Let\'s face the qiblah and pray'),
        };
  @override
  String get praise => t('صليت مع البنت ${_p.$1}', 'You prayed ${_p.$2} with her');
  @override
  List<Widget> stage(Size z) => over
      ? [center(z, 'r/ps-7-g', size: .8, y: .45)]
      : [
          whole(z, on: step > 1 ? {'p': '2'} : indoors, face: step > 1 ? 'joy' : ''),
        ];
  @override
  List<Thing> get things => [
    Thing('0', picture: 'r/rt-wudu', label: t('الوضوء', 'Wudu'), off: step != 0),
    Thing('1', piece: 'p2', label: t('ثوب الصلاة', 'Prayer dress'), off: step != 1),
    Thing('2', picture: 'r/rt-pray', label: t('نصلي معا', 'Pray together'), off: step != 2),
  ];

  @override
  Future<void> use(String thing) async {
    if (thing == '1') {
      app.sound.fx(Fx.ok);
      return next();
    }
    final wudu = thing == '0';
    var end = false;
    await Navigator.push(
      context,
      rise<void>(WatchScreen(title: wudu ? t('الوضوء كاملا', 'The whole wudu') : title, steps: wudu ? wuduAll(app) : prayerSteps(app, _p.$3), onEnd: () => end = true)),
    );
    if (!mounted || !end) return;
    wudu ? next() : win();
  }
}

class TeethScreen extends StatefulWidget {
  const TeethScreen(this.time, {super.key});
  final int time;
  @override
  State<TeethScreen> createState() => _TeethState();
}

class _TeethState extends PlayState<TeethScreen> {
  @override
  String get id => 'teeth${widget.time}';
  @override
  int get time => widget.time;
  @override
  String get title => t('ننظف أسنانها', 'Brush her teeth');
  @override
  String get says => over
      ? t('أسناني نظيفة وتلمع!', 'My teeth are clean and shiny!')
      : step == 0
      ? t('حركي الفرشاة على أسنانها', 'Move the brush over her teeth')
      : t('والآن المضمضة بالماء', 'Now rinse with water');
  @override
  String get praise => t('ابتسامة نظيفة تفرح كل من يراها', 'A clean smile makes everyone happy');
  @override
  Rub? get rub => step == 0 ? Rub('r/dy-brush', mouth, .3, 5) : null;
  @override
  void rubDone() => next();
  @override
  List<Widget> stage(Size z) => [big(z, face: over ? 'joy' : 'teeth')];
  @override
  List<Thing> get things => [Thing('w', picture: 'r/dy-water', label: t('الماء', 'Water'))];
  @override
  void use(String thing) {
    app.sound.fx(Fx.splash);
    win();
  }
}

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});
  @override
  State<SleepScreen> createState() => _SleepState();
}

class _SleepState extends PlayState<SleepScreen> {
  @override
  String get id => 'sleep';
  @override
  bool get again => false;
  @override
  String get title => t('وقت النوم', 'Bedtime');
  @override
  String get says => over
      ? t('تصبحين على خير!', 'Good night!')
      : step == 0
      ? t('نقول معا دعاء النوم', 'Let\'s say the bedtime dua')
      : t('أطفئي المصباح لتنام', 'Tap the lamp to turn it off');
  @override
  String get praise => t('نامت البنت مبكرا، وغدا يوم جميل', 'She went to bed early, and tomorrow is a lovely day');
  @override
  Widget get background => Image.asset(img('r/dy-bed'), fit: BoxFit.cover);
  @override
  List<Widget> stage(Size z) => [
    Positioned.fill(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: over ? .55 : 0,
          duration: const Duration(milliseconds: 900),
          child: const ColoredBox(color: Color(0xFF0B1240)),
        ),
      ),
    ),
    if (step == 1 && !over)
      Positioned(
        left: z.width * .5,
        top: z.height * .16,
        width: z.width * .3,
        height: z.height * .34,
        child: Press(
          label: t('المصباح', 'The lamp'),
          onTap: win,
          child: const Pulse(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0xAAFFF0B0), Color(0x00FFF0B0)]),
              ),
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
  ];
  @override
  Widget get tray => step == 0 ? one(t('باسمك اللهم أموت وأحيا', 'Bismika Allahumma amutu wa ahya'), next, picture: 'r/hb-dua') : const SizedBox();
}

// ---------------------------------------------------------------- the seven daily activities

class CombScreen extends StatefulWidget {
  const CombScreen({super.key});
  @override
  State<CombScreen> createState() => _CombState();
}

class _CombState extends PlayState<CombScreen> {
  late Outfit _on;
  bool _joy = false;
  @override
  String get id => 'comb';
  @override
  String get title => t('أمشط شعرها', 'Comb her hair');
  @override
  void init() {
    _joy = false;
    _on = {...indoors}..removeWhere((k, _) => 'hpw'.contains(k));
    _on['r'] ??= '5';
  }

  @override
  String get says => over
      ? t('شعري جميل، شكرا لك!', 'My hair is lovely, thank you!')
      : step == 0
      ? t('مرري الفرشاة على شعرها برفق', 'Brush her hair gently')
      : t('أي تسريحة تختارين لي؟', 'Which style will you choose?');
  @override
  String get praise => t('مشطت شعرها برفق وصار مرتبا', 'You brushed her hair gently');
  @override
  Rub? get rub => step == 0 ? const Rub('r/dy-hairbrush', Offset(.5, .42), .42, 7) : null;
  @override
  void rubbing(double part) {
    if (part > .5 && !_joy) setState(() => _joy = true);
  }

  @override
  void rubDone() => next();
  @override
  List<Widget> stage(Size z) => [big(z, on: _on, face: over || _joy ? 'joy' : '')];
  @override
  Widget? get tray => step == 0
      ? null
      : Row(
          children: [
            for (var i = 1; i <= 6; i++)
              if (room.open('r$i'))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Press(
                      label: pieceName('r$i', app.store.isAr),
                      onTap: () => setState(() => _on['r'] = '$i'),
                      child: Container(
                        height: double.infinity,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: _on['r'] == '$i' ? const Color(0xFFD9F8EC) : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _on['r'] == '$i' ? good : Colors.white, width: 3),
                        ),
                        child: Center(child: Piece('r$i')),
                      ),
                    ),
                  ),
                ),
            const SizedBox(width: 6),
            RoundPic(
              picture: 'r/ui-check',
              size: 64,
              label: t('هذه أجمل', 'This one'),
              onTap: () {
                room.wear('r${_on['r']}');
                win();
              },
            ),
          ],
        );
}

class WashScreen extends StatefulWidget {
  const WashScreen({super.key});
  @override
  State<WashScreen> createState() => _WashState();
}

class _WashState extends PlayState<WashScreen> {
  static const _clothes = ['d2', 'b5', 'k2', 'd6', 'b2'];
  final _in = <String>{}, _up = <String>{};
  bool _spin = false;
  double _flat = 0;
  @override
  String get id => 'wash';
  @override
  String get title => t('نغسل الملابس', 'Wash the clothes');
  @override
  void init() {
    _in.clear();
    _up.clear();
    _spin = false;
    _flat = 0;
  }

  @override
  String get says => over
      ? t('ملابسي نظيفة ومرتبة!', 'My clothes are clean and tidy!')
      : switch (step) {
          0 => t('ضعي الملابس في الغسالة', 'Put the clothes in the washer'),
          1 => t('أضيفي الصابون', 'Add the soap'),
          2 => t('اضغطي على الغسالة لتعمل', 'Tap the washer to start it'),
          3 => t('علقي الملابس على الحبل لتجف', 'Hang the clothes up to dry'),
          _ => t('حركي المكواة على الفستان', 'Move the iron over the dress'),
        };
  @override
  String get praise => t('ساعدت في غسل الملابس وترتيبها', 'You helped wash and iron the clothes');
  @override
  Rub? get rub => step == 4 ? const Rub('r/dy-iron', Offset(.5, .58), .4, 5) : null;
  @override
  void rubbing(double part) => _flat = part;
  @override
  void rubDone() => win();

  @override
  List<Widget> stage(Size z) {
    if (over) return [whole(z, face: 'joy', height: .72, x: .5)];
    if (step < 3) {
      final s = min(z.width * .8, z.height * .8);
      return [
        Positioned(
          left: (z.width - s) / 2,
          bottom: z.height * .02,
          width: s,
          height: s,
          child: Press(
            label: t('الغسالة', 'The washer'),
            onTap: _start,
            child: Pulse(
              on: step == 2 && !_spin,
              child: _Shaking(
                on: _spin,
                child: Stack(
                  children: [
                    Positioned.fill(child: Image.asset(img('r/dy-washer'))),
                    Positioned(
                      left: s * .37,
                      top: s * .42,
                      width: s * .26,
                      height: s * .26,
                      child: ClipOval(
                        child: _Turning(
                          on: _spin,
                          child: Stack(
                            children: [
                              for (final (i, x) in _in.toList().reversed.take(3).indexed)
                                Positioned(left: s * const [.02, .09, .06][i], top: s * const [.08, .02, .11][i], width: s * .15, height: s * .15, child: Piece(x)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ];
    }
    if (step == 3) {
      return [
        Positioned(right: 10, top: z.height * .14, width: z.width * .2, child: Image.asset(img('r/dy-sun'))),
        Positioned(
          left: 0,
          right: 0,
          top: z.height * .44,
          child: Container(height: 5, color: const Color(0xFFB98A5E)),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: z.height * .43,
          height: z.height * .4,
          child: Row(
            children: [
              for (final x in _clothes)
                Expanded(
                  child: AnimatedOpacity(
                    opacity: _up.contains(x) ? 1 : .18,
                    duration: const Duration(milliseconds: 300),
                    child: Align(alignment: Alignment.topCenter, child: Piece(x)),
                  ),
                ),
            ],
          ),
        ),
      ];
    }
    final s = min(z.width, z.height) * .8;
    return [
      Positioned(
        left: (z.width - s) / 2,
        top: z.height * .56 - s / 2,
        width: s,
        height: s,
        child: Transform(alignment: Alignment.center, transform: Matrix4.skewX(.09 * (1 - _flat) * sin(_flat * 30)), child: const Piece('d2')),
      ),
    ];
  }

  @override
  List<Thing> get things => switch (step) {
    0 => [for (final x in _clothes) Thing(x, piece: x, gone: _in.contains(x))],
    1 => [Thing('soap', picture: 'r/dy-soapbox', label: t('الصابون', 'Soap'))],
    3 => [for (final x in _clothes) Thing(x, piece: x, gone: _up.contains(x))],
    _ => const [],
  };

  void _start() {
    if (step != 2 || _spin) return;
    setState(() => _spin = true);
    app.sound.fx(Fx.splash);
    later(1300, () => app.sound.fx(Fx.splash));
    later(2600, () {
      _spin = false;
      next();
    });
  }

  @override
  void use(String thing) {
    app.sound.fx(step == 1 ? Fx.drop : Fx.pop);
    if (step == 0) {
      setState(() => _in.add(thing));
      if (_in.length == _clothes.length) next();
    } else if (step == 1) {
      next();
    } else if (step == 3) {
      setState(() => _up.add(thing));
      if (_up.length == _clothes.length) later(500, next);
    }
  }
}

class _Turning extends StatefulWidget {
  const _Turning({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  State<_Turning> createState() => _TurningState();
}

class _TurningState extends State<_Turning> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  @override
  void didUpdateWidget(_Turning old) {
    super.didUpdateWidget(old);
    widget.on ? _c.repeat() : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: widget.child);
}

class _Shaking extends StatefulWidget {
  const _Shaking({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  State<_Shaking> createState() => _ShakingState();
}

class _ShakingState extends State<_Shaking> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  @override
  void didUpdateWidget(_Shaking old) {
    super.didUpdateWidget(old);
    widget.on ? _c.repeat() : _c.reset();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, c) => Transform.translate(offset: Offset(sin(_c.value * 2 * pi) * 4, 0), child: c),
    child: widget.child,
  );
}

class SkyScreen extends StatefulWidget {
  const SkyScreen({super.key});
  @override
  State<SkyScreen> createState() => _SkyState();
}

class _SkyState extends PlayState<SkyScreen> {
  static const _all = [
    ('sun', 'الجو مشمس وحار، ماذا ألبس؟', 'It is sunny and hot, what do I wear?', ['d6', 't1', 'l1']),
    ('rain', 'السماء تمطر، ماذا ألبس؟', 'It is raining, what do I wear?', ['o2', 's5', 'g3']),
    ('snow', 'الثلج ينزل والجو بارد، ماذا ألبس؟', 'It is snowing and cold, what do I wear?', ['o1', 't2', 'f1']),
    ('wind', 'الريح قوية والجو بارد، ماذا ألبس؟', 'It is windy and cold, what do I wear?', ['o3', 'f1', 's6']),
  ];
  late (String, String, String, List<String>) _w;
  late Outfit _on;
  late List<String> _choice;
  final _got = <String>{};

  @override
  String get id => 'sky';
  @override
  String get title => t('ملابس الطقس', 'Dress for the weather');
  @override
  void init() {
    final at = (app.store.dayNumber + room.times('sky')) % 4;
    _w = _all[at];
    _on = {'b': '1', 'k': '1', 'h': '4'};
    _got.clear();
    // what is warm enough for snow is not wrong in the wind, so it is not offered there
    final also = switch (at) {
      3 => ['o1', 't2'],
      2 => ['o3', 's6'],
      _ => const <String>[],
    };
    final others = {
      for (final x in _all)
        if (x != _w) ...x.$4,
    }.where((x) => !_w.$4.contains(x) && !also.contains(x)).toList()..shuffle(r);
    _choice = [..._w.$4, ...others.take(3)]..shuffle(r);
  }

  @override
  String get says => over ? t('أنا جاهزة لهذا الجو، شكرا!', 'I am ready for this weather, thank you!') : t(_w.$2, _w.$3);
  @override
  String get praise => t('اخترت الملابس المناسبة للجو', 'You chose the right clothes for the weather');
  @override
  Widget get background => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: switch (_w.$1) {
          'sun' => const [Color(0xFF7FD6FF), Color(0xFFFFF0BF)],
          'rain' => const [Color(0xFF7C93AE), Color(0xFFC9D8E2)],
          'snow' => const [Color(0xFFA9C4E4), Color(0xFFFFFFFF)],
          _ => const [Color(0xFF9CC7D6), Color(0xFFE6F2DA)],
        },
      ),
    ),
  );
  @override
  List<Widget> stage(Size z) => [
    Positioned(
      right: 12,
      top: z.height * .14,
      width: z.width * .26,
      child: Floaty(child: Image.asset(img('r/dy-${_w.$1}'))),
    ),
    whole(z, on: _on, face: over || _got.isNotEmpty ? 'joy' : '', x: over ? .36 : .5, height: over ? .74 : .84),
  ];
  @override
  List<Thing> get things => [for (final x in _choice) Thing(x, piece: x, gone: _got.contains(x))];
  @override
  void use(String thing) {
    if (!_w.$4.contains(thing)) {
      app.sound.fx(Fx.no);
      return talk(t('${pieceName(thing, true)} ليوم آخر. ماذا يناسب هذا الجو؟', 'That is for another day. What suits this weather?'));
    }
    app.sound.fx(Fx.ok);
    setState(() {
      _got.add(thing);
      if (thing[0] == 'd') _on.removeWhere((k, _) => 'bk'.contains(k));
      _on[thing[0]] = thing.substring(1);
    });
    if (_got.length == 3) win();
  }
}

/// The door of grandma's house, with the girl and what she brings.
List<Widget> _door(PlayState s, Size z, Widget brings) {
  final on = dressed(s.room.on) ? {...s.room.on} : {'d': '2', 'h': '4', 's': '2'};
  return [
    Positioned(right: z.width * .02, top: z.height * .16, height: z.height * .5, child: Image.asset(img('r/ed-visit'))),
    s.whole(z, on: on..remove('g'), face: 'joy', x: .32, height: .76),
    Positioned(left: z.width * .28, top: z.height * .5, width: z.width * .24, height: z.width * .24, child: brings),
  ];
}

class GrandmaGiftScreen extends StatefulWidget {
  const GrandmaGiftScreen({super.key});
  @override
  State<GrandmaGiftScreen> createState() => _GrandmaGiftState();
}

class _GrandmaGiftState extends PlayState<GrandmaGiftScreen> {
  String _what = '', _paper = '1', _bow = '1';
  @override
  String get id => 'gift';
  @override
  String get title => t('هدية لجدتي', 'A gift for grandma');
  @override
  String get says => over
      ? t('هذه لك يا جدتي!', 'This is for you, grandma!')
      : switch (step) {
          0 => t('ماذا نهدي جدتي؟', 'What shall we give grandma?'),
          1 => t('ضعي الهدية في العلبة', 'Put it in the box'),
          2 => t('اختاري ورق التغليف', 'Choose the paper'),
          3 => t('اختاري الشريط', 'Choose the ribbon'),
          _ => t('الهدية جاهزة! هيا إلى جدتي', 'It is ready! Let\'s go to grandma'),
        };
  @override
  String get praise => t('تهادوا تحابوا. فرحت جدتي بالهدية كثيرا', 'Give gifts and you will love one another. Grandma was so happy');
  Widget _box({bool bow = true}) => _GiftBox(_paper, bow ? _bow : null);
  @override
  List<Widget> stage(Size z) {
    if (over) return _door(this, z, _box());
    final s = min(z.width, z.height) * .6;
    return [
      if (step > 2)
        Positioned(
          left: (z.width - s) / 2,
          top: z.height * .56 - s / 2,
          width: s,
          height: s,
          child: _box(bow: step > 3),
        )
      else if (step > 0)
        center(z, 'r/dy-box', size: .66)
      else
        whole(z, height: .8),
    ];
  }

  @override
  List<Thing> get things => switch (step) {
    0 => [
      Thing('shawl', picture: 'r/dy-shawl', label: t('شال', 'Shawl')),
      Thing('perfume', picture: 'r/dy-perfume', label: t('عطر', 'Perfume')),
      Thing('frame', picture: 'r/dy-frame', label: t('لوحة', 'Picture')),
    ],
    1 => [Thing(_what, picture: 'r/dy-$_what')],
    2 => [
      for (final i in ['1', '2', '3']) Thing(i, picture: 'r/dy-wrap$i'),
    ],
    _ => [
      for (final i in ['1', '2']) Thing(i, picture: 'r/dy-bow$i'),
    ],
  };
  @override
  Widget? get tray => step == 4 ? one(t('أعطيها لجدتي', 'Give it to grandma'), win, picture: 'r/ui-gift') : null;
  @override
  void use(String thing) {
    app.sound.fx(Fx.ok);
    if (step == 0) _what = thing;
    if (step == 2) _paper = thing;
    if (step == 3) _bow = thing;
    next();
  }
}

class _GiftBox extends StatelessWidget {
  const _GiftBox(this.paper, this.bow);
  final String paper;
  final String? bow;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final s = c.biggest.shortestSide;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: s * .12,
            right: s * .12,
            top: s * .2,
            bottom: s * .06,
            child: CustomPaint(painter: _PaperPainter(paper)),
          ),
          if (bow != null) Positioned(left: s * .24, top: s * -.04, width: s * .52, height: s * .4, child: Image.asset(img('r/dy-bow$bow'))),
        ],
      );
    },
  );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.paper);
  final String paper;
  @override
  void paint(Canvas canvas, Size z) {
    final color = switch (paper) {
      '1' => const Color(0xFFF583AD),
      '2' => const Color(0xFF3F87D6),
      _ => const Color(0xFF7DBB4E),
    };
    final box = RRect.fromRectAndRadius(Offset.zero & z, Radius.circular(z.width * .07)),
        lid = RRect.fromRectAndRadius(Rect.fromLTWH(-z.width * .04, 0, z.width * 1.08, z.height * .22), Radius.circular(z.width * .06));
    canvas.drawRRect(box, Paint()..color = color);
    canvas.save();
    canvas.clipRRect(box);
    final dot = Paint()..color = paper == '2' ? const Color(0xFFFFE27A) : Colors.white, g = z.width / 6;
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 7; x++) {
        final o = Offset((x + (y.isOdd ? .5 : 0)) * g, z.height * .26 + y * g * .8);
        paper == '2' ? canvas.drawPath(starPath(o, g * .22), dot) : canvas.drawCircle(o, g * .14, dot);
      }
    }
    canvas.drawRect(Rect.fromLTWH(z.width * .86, 0, z.width * .14, z.height), Paint()..color = const Color(0x14000000));
    canvas.restore();
    canvas.drawRRect(lid.shift(const Offset(0, 4)), Paint()..color = const Color(0x26000000));
    canvas.drawRRect(lid, Paint()..color = Color.lerp(color, Colors.white, .16)!);
    canvas.drawRect(Rect.fromLTWH(z.width * .43, 0, z.width * .14, z.height), Paint()..color = const Color(0x99FFFFFF));
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.paper != paper;
}

class TeaScreen extends StatefulWidget {
  const TeaScreen({super.key});
  @override
  State<TeaScreen> createState() => _TeaState();
}

class _TeaState extends PlayState<TeaScreen> {
  int _cups = 0;
  final _added = <String>{};
  @override
  String get id => 'tea';
  @override
  String get title => t('شاي لجدتي', 'Tea for grandma');
  @override
  void init() {
    _cups = 0;
    _added.clear();
  }

  bool get _ready => _cups == 2 && _added.length == 3;
  @override
  String get says => over
      ? t('تفضلي الشاي يا جدتي!', 'Here is your tea, grandma!')
      : _ready
      ? t('الشاي جاهز!', 'The tea is ready!')
      : _cups < 2
      ? t('صبي الشاي في الكأسين', 'Pour the tea into the two glasses')
      : t('أضيفي السكر والنعناع والمعمول', 'Add the sugar, the mint and the maamoul');
  @override
  String get praise => t('قدمت الشاي لجدتك بأدب، فدعت لك', 'You served grandma politely, and she made dua for you');
  Widget _set() => LayoutBuilder(
    builder: (_, c) {
      final s = c.biggest.shortestSide;
      Widget at(double x, double y, double w, String p) => Positioned(left: s * x, top: s * y, width: s * w, height: s * w, child: Image.asset(img(p)));
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: s * .4,
            width: s,
            height: s * .5,
            child: Image.asset(img('r/dy-tray'), fit: BoxFit.fill),
          ),
          at(.18, .28, .3, _cups > 0 ? 'r/dy-tea' : 'r/dy-glass'),
          at(.52, .28, .3, _cups > 1 ? 'r/dy-tea' : 'r/dy-glass'),
          if (_added.contains('maamoul')) at(.34, .54, .32, 'r/dy-maamoul'),
          if (_added.contains('mint')) at(.74, .5, .2, 'r/dy-mint'),
          if (_added.contains('sugar')) at(.05, .5, .22, 'r/dy-sugar'),
        ],
      );
    },
  );
  @override
  List<Widget> stage(Size z) {
    if (over) return _door(this, z, _set());
    final s = min(z.width * .92, z.height * .8);
    return [Positioned(left: (z.width - s) / 2, top: z.height * .56 - s / 2, width: s, height: s, child: _set())];
  }

  @override
  List<Thing> get things => [
    Thing('pot', picture: 'r/dy-pot', label: t('الشاي', 'Tea'), gone: _cups > 1),
    for (final (k, ar, en) in const [('sugar', 'السكر', 'Sugar'), ('mint', 'النعناع', 'Mint'), ('maamoul', 'المعمول', 'Maamoul')])
      Thing(k, picture: 'r/dy-$k', label: t(ar, en), off: _cups < 2, gone: _added.contains(k)),
  ];
  @override
  Widget? get tray => _ready ? one(t('قدميه لجدتي باليمين', 'Serve it with your right hand'), win, picture: 'r/dy-tea') : null;
  @override
  void use(String thing) {
    app.sound.fx(thing == 'pot' ? Fx.drop : Fx.ok);
    setState(() => thing == 'pot' ? _cups++ : _added.add(thing));
  }
}

class RabbitScreen extends StatefulWidget {
  const RabbitScreen({super.key});
  @override
  State<RabbitScreen> createState() => _RabbitState();
}

class _RabbitState extends PlayState<RabbitScreen> {
  static const _care = [
    ('carrot', 'الجزرة', 'Carrot', '-eat', 'يأكل الجزرة بفرح!', 'He loves the carrot!'),
    ('bowl', 'الماء', 'Water', '-joy', 'شرب الماء، شكرا!', 'He drank his water!'),
    ('petbrush', 'الفرشاة', 'Brush', '-joy', 'فراؤه ناعم الآن!', 'His fur is soft now!'),
    ('lettuce', 'الخس', 'Lettuce', '-eat', 'قضمة خضراء لذيذة!', 'A tasty green bite!'),
    ('petbed', 'السرير', 'Bed', '-sleep', 'نام الأرنب، اخفضي صوتك', 'He is asleep, shh'),
  ];
  final _done = <String>{};
  String _face = '';
  @override
  String get id => 'rab';
  @override
  String get title => t('أرنبي الصغير', 'My little rabbit');
  @override
  void init() {
    _done.clear();
    _face = '';
  }

  @override
  String get says => over ? t('نام الأرنب، اخفضي صوتك', 'He is asleep, shh') : t('أطعمي الأرنب واسقيه ومشطي فراءه', 'Feed the rabbit, give him water and brush him');
  @override
  String get praise => t('الراحمون يرحمهم الرحمن. أحسنت إلى الأرنب', 'The merciful are shown mercy by the Most Merciful');
  @override
  List<Widget> stage(Size z) {
    final s = min(z.width, z.height) * .7, up = over ? .42 : .58;
    return [
      if (_face == '-sleep')
        Positioned(
          left: (z.width - s) / 2,
          top: z.height * up - s * .1,
          width: s,
          height: s * .6,
          child: Image.asset(img('r/dy-petbed'), fit: BoxFit.fill),
        ),
      Positioned(
        left: (z.width - s) / 2 + (_face == '-sleep' ? s * .14 : 0),
        top: z.height * up - s * (_face == '-sleep' ? .32 : .5),
        width: _face == '-sleep' ? s * .72 : s,
        height: _face == '-sleep' ? s * .72 : s,
        child: Semantics(
          button: true,
          label: t('الأرنب', 'The rabbit'),
          child: GestureDetector(
            onTap: over
                ? null
                : () {
                    app.sound.fx(Fx.chirp);
                    setState(() => _face = '-joy');
                    later(1200, () => setState(() => _face = ''));
                  },
            child: Floaty(
              amount: _face.isEmpty ? 3 : 8,
              period: Duration(milliseconds: _face.isEmpty ? 2600 : 700),
              child: Image.asset(img('r/dy-rab$_face'), gaplessPlayback: true),
            ),
          ),
        ),
      ),
    ];
  }

  @override
  List<Thing> get things => [
    for (final x in _care) Thing(x.$1, picture: 'r/dy-${x.$1}', label: t(x.$2, x.$3), gone: _done.contains(x.$1), off: x.$1 == 'petbed' && _done.length < 4),
  ];
  @override
  void use(String thing) {
    final x = _care.firstWhere((x) => x.$1 == thing);
    app.sound.fx(Fx.ok);
    setState(() {
      _done.add(thing);
      _face = x.$4;
    });
    talk(t(x.$5, x.$6));
    later(1700, () {
      if (thing == 'petbed') return win();
      if (_face == x.$4) setState(() => _face = '');
    });
  }
}

class DecorScreen extends StatefulWidget {
  const DecorScreen({super.key});
  @override
  State<DecorScreen> createState() => _DecorState();
}

class _DecorState extends PlayState<DecorScreen> {
  /// Where a decoration first appears.
  static const _all = {
    'stars': (40.0, 24.0),
    'moon': (74.0, 84.0),
    'plant': (12.0, 78.0),
    'shelf': (24.0, 34.0),
    'lantern': (32.0, 90.0),
    'crescent': (64.0, 28.0),
    'teddy': (14.0, 92.0),
    'cushion': (54.0, 92.0),
    'house': (72.0, 70.0),
  };
  late List<(String, double, double)> _d;
  @override
  String get id => 'deco';
  @override
  String get title => t('أزين غرفتي', 'Decorate my room');
  @override
  void init() => _d = [...room.decor];
  @override
  String get says => over ? t('ما أجمل غرفتنا!', 'Our room is so lovely!') : t('اختاري الزينة واسحبيها إلى مكانها', 'Pick a decoration and drag it into place');
  @override
  String get praise => t('زينت الغرفة، وستبقى الزينة فيها', 'The decorations will stay in the room');
  @override
  List<Widget> stage(Size z) => [
    if (over) whole(z, face: 'joy', height: .7),
    for (final (i, d) in _d.indexed)
      Positioned(
        left: z.width * d.$2 / 100 - z.width * .1,
        top: z.height * d.$3 / 100 - z.width * .19,
        width: z.width * .2,
        height: z.width * .2,
        child: GestureDetector(
          onPanUpdate: over
              ? null
              : (e) => setState(() => _d[i] = (d.$1, (_d[i].$2 + e.delta.dx / z.width * 100).clamp(8, 92), (_d[i].$3 + e.delta.dy / z.height * 100).clamp(22, 97))),
          child: Image.asset(img('r/dy-${d.$1}')),
        ),
      ),
  ];
  @override
  Widget get tray => Row(
    children: [
      Expanded(
        child: Column(
          children: [
            for (final row in [_all.keys.take(5), _all.keys.skip(5)])
              Expanded(
                child: Row(
                  children: [
                    for (final k in row)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Press(
                            label: k,
                            onTap: () => setState(() {
                              final i = _d.indexWhere((d) => d.$1 == k);
                              i >= 0 ? _d.removeAt(i) : _d.add((k, _all[k]!.$1, _all[k]!.$2));
                            }),
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: _d.any((d) => d.$1 == k) ? const Color(0xFFD9F8EC) : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Image.asset(img('r/dy-$k')),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 6),
      RoundPic(
        picture: 'r/ui-check',
        size: 66,
        label: t('تم', 'Done'),
        onTap: () {
          if (_d.isEmpty) return;
          room.decor = _d;
          win();
        },
      ),
    ],
  );
}

// ---------------------------------------------------------------- the five hobbies

class SewScreen extends StatefulWidget {
  const SewScreen({super.key});
  @override
  State<SewScreen> createState() => _SewState();
}

class _SewState extends PlayState<SewScreen> {
  static const _shapes = [
    [Offset(50, 86), Offset(20, 58), Offset(12, 36), Offset(24, 20), Offset(40, 22), Offset(50, 34), Offset(60, 22), Offset(76, 20), Offset(88, 36), Offset(80, 58)],
    [Offset(50, 12), Offset(61, 38), Offset(89, 40), Offset(67, 58), Offset(75, 86), Offset(50, 70), Offset(25, 86), Offset(33, 58), Offset(11, 40), Offset(39, 38)],
    [Offset(50, 14), Offset(68, 22), Offset(86, 40), Offset(78, 62), Offset(62, 84), Offset(38, 84), Offset(22, 62), Offset(14, 40), Offset(32, 22)],
  ];
  static const _colors = [Color(0xFFFF7EB6), Color(0xFFFFB74D), Color(0xFF7E8BFF)];
  int _n = 0, _at = 0;
  Offset? _needle;
  @override
  String get id => 'sew';
  @override
  String get title => t('الخياطة', 'Sewing');
  @override
  void init() {
    _n = room.times('sew') % 3;
    _at = 0;
    _needle = null;
  }

  @override
  String get says => over ? t('ما أجملها!', 'So lovely!') : t('اسحبي الإبرة من ثقب إلى الذي بعده', 'Drag the needle from hole to hole');
  @override
  String get praise => t('خطت وسادة جميلة!', 'You sewed a lovely cushion!');

  void _sew(Offset p, double s) {
    setState(() => _needle = p);
    final l = _shapes[_n], want = l[_at % l.length] / 100 * s;
    if ((p - want).distance > s * .085) return;
    app.sound.fx(Fx.tap);
    setState(() => _at++);
    if (_at > l.length) win();
  }

  @override
  List<Widget> stage(Size z) {
    final s = min(z.width * .92, z.height * (over ? .6 : .84)), l = _shapes[_n];
    return [
      Positioned(
        left: (z.width - s) / 2,
        top: over ? z.height * .16 : (z.height - s) / 2 + z.height * .05,
        width: s,
        height: s,
        child: GestureDetector(
          onPanStart: over ? null : (d) => _sew(d.localPosition, s),
          onPanUpdate: over ? null : (d) => _sew(d.localPosition, s),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _SewPainter(l, _colors[_n], over ? l.length + 1 : _at, over))),
              if (!over)
                () {
                  final p = _needle ?? l[0] / 100 * s;
                  // the point of the needle is at the finger
                  return Positioned(
                    left: p.dx - s * .02,
                    top: p.dy - s * .2,
                    width: s * .2,
                    height: s * .2,
                    child: IgnorePointer(child: Image.asset(img('r/ho-needle'))),
                  );
                }(),
            ],
          ),
        ),
      ),
    ];
  }

  @override
  Widget get tray => Center(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i <= _shapes[_n].length; i++)
          Padding(
            padding: const EdgeInsets.all(3),
            child: CircleAvatar(radius: 9, backgroundColor: i < _at ? good : Colors.white),
          ),
      ],
    ),
  );
}

class _SewPainter extends CustomPainter {
  const _SewPainter(this.points, this.color, this.at, this.ready);
  final List<Offset> points;
  final Color color;
  final int at;
  final bool ready;
  @override
  void paint(Canvas canvas, Size z) {
    Offset p(int i) => points[i % points.length] / 100 * z.width;
    final shape = Path()..addPolygon([for (var i = 0; i < points.length; i++) p(i)], true);
    canvas.drawPath(shape.shift(Offset(0, z.width * .02)), Paint()..color = const Color(0x33000000));
    canvas.drawPath(shape, Paint()..color = ready ? color : Color.lerp(color, Colors.white, .45)!);
    final edge = Paint()
      ..color = ready ? color : Color.lerp(color, Colors.white, .45)!
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = z.width * .1;
    canvas.drawPath(shape, edge);
    final thread = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round
      ..strokeWidth = z.width * .018;
    for (var i = 1; i < at; i++) {
      final a = p(i - 1), b = p(i);
      for (var k = 0; k < 5; k++) {
        canvas.drawLine(Offset.lerp(a, b, k / 5 + .03)!, Offset.lerp(a, b, k / 5 + .13)!, thread);
      }
    }
    if (ready) return;
    for (var i = 0; i < points.length; i++) {
      final now = i == at % points.length;
      canvas.drawCircle(p(i), z.width * (now ? .045 : .032), Paint()..color = Colors.white);
      canvas.drawCircle(
        p(i),
        z.width * (now ? .032 : .02),
        Paint()
          ..color = now
              ? const Color(0xFFFFB300)
              : i < at
              ? good
              : ink,
      );
    }
  }

  @override
  bool shouldRepaint(_SewPainter old) => old.at != at || old.ready != ready || old.points != points;
}

class ReadScreen extends StatefulWidget {
  const ReadScreen({super.key});
  @override
  State<ReadScreen> createState() => _ReadState();
}

/// Three pictures of a story, to be put in order.
class _ReadState extends PlayState<ReadScreen> {
  late int _story;
  late List<int> _mix;
  final _picked = <int>[];
  int _miss = -1, _wrongs = 0;
  @override
  String get id => 'read';
  @override
  String get title => t('القراءة', 'Reading');
  @override
  void init() {
    _story = (room.times('read') * 3 + 2) % app.content.stories.length;
    _mix = [0, 1, 2];
    do {
      _mix.shuffle(r);
    } while (_mix[0] == 0 && _mix[1] == 1);
    _picked.clear();
    _miss = -1;
  }

  @override
  String get says => over ? app.content.stories[_story].title : t('ماذا حدث أولا؟ ثم ماذا؟', 'What came first? And then?');
  @override
  String get praise => t('رتبت القصة كما حدثت', 'You put the story in order');
  @override
  List<Widget> stage(Size z) => [
    Positioned(
      left: 14,
      right: 14,
      top: isShort(context) ? 58 : 76,
      bottom: over ? 170 : 12,
      child: Column(
        children: [
          for (final k in over ? [0, 1, 2] : _mix)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Shake(
                  times: k == _miss ? _wrongs : 0,
                  child: Press(
                    label: t('صورة ${k + 1}', 'Picture ${k + 1}'),
                    onTap: over || _picked.contains(k) ? null : () => _pick(k),
                    child: AspectRatio(
                      aspectRatio: 1.5,
                      child: Stack(
                        children: [
                          Positioned.fill(child: Framed(app.content.stories[_story].picture(k, true))),
                          if (over || _picked.contains(k))
                            Positioned(
                              left: 10,
                              top: 10,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: good,
                                child: Text(app.store.num(k + 1), style: disp(22, h: 1.2)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  ];
  @override
  Widget get tray => one(t('اقرئي القصة كلها', 'Read the whole story'), () => Navigator.push(context, rise<void>(BookScreen.story(_story))), picture: 'n/ic-stories');
  void _pick(int k) {
    if (k != _picked.length) {
      app.sound.fx(Fx.no);
      return setState(() {
        _miss = k;
        _wrongs++;
      });
    }
    app.sound.fx(Fx.ok);
    setState(() => _picked.add(k));
    if (_picked.length == 3) later(700, win);
  }
}

class CookScreen extends StatefulWidget {
  const CookScreen({super.key});
  @override
  State<CookScreen> createState() => _CookState();
}

/// The ingredients in their order, mixing, the oven, and decorating.
class _CookState extends PlayState<CookScreen> {
  late List<(String, int)> _recipe;
  int _i = 0, _n = 0, _mixed = 0;
  String _top = 'strawberry';
  final _tops = <(String, Offset)>[];
  static const _toppings = ['strawberry', 'cherry', 'blueberry', 'choco', 'heart', 'sprinkles'];
  @override
  String get id => 'cook';
  @override
  String get title => t('الطبخ', 'Cooking');
  @override
  void init() {
    _recipe = const [('egg', 2), ('milk', 1), ('flour', 2), ('butter', 1)].take(3 + room.times('cook') % 2).toList();
    _i = _n = _mixed = 0;
    _tops.clear();
  }

  @override
  String get says => over
      ? t('كعكة لذيذة، الحمد لله!', 'A delicious cake, alhamdulillah!')
      : switch (step) {
          0 => t('ضعي المقادير بالترتيب', 'Add the ingredients in order'),
          1 => t('اضغطي على الوعاء لتخلطي', 'Tap the bowl to mix'),
          2 => t('الكعكة في الفرن', 'The cake is in the oven'),
          _ => t('زيني الكعكة كما تحبين', 'Decorate the cake as you like'),
        };
  @override
  String get praise => t('خبزت كعكة لأهلك بيديك', 'You baked a cake for your family');

  @override
  List<Widget> stage(Size z) {
    final s = min(z.width, z.height) * .62;
    if (step == 3 || over) {
      return [
        Positioned(
          left: (z.width - s) / 2,
          top: z.height * (over ? .4 : .56) - s / 2,
          width: s,
          height: s,
          child: GestureDetector(
            onTapUp: over
                ? null
                : (d) {
                    app.sound.fx(Fx.pop);
                    setState(() => _tops.add((_top, d.localPosition / s)));
                  },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: Image.asset(img('r/ho-cake'))),
                for (final x in _tops)
                  Positioned(left: x.$2.dx * s - s * .09, top: x.$2.dy * s - s * .11, width: s * .18, height: s * .18, child: Image.asset(img('r/ho-${x.$1}'))),
              ],
            ),
          ),
        ),
      ];
    }
    if (step == 2) {
      return [
        center(z, 'r/ho-oven', size: .8),
        Positioned(
          left: z.width / 2 - s * .2,
          top: z.height * .58,
          width: s * .4,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: .5, end: 1),
            duration: const Duration(milliseconds: 2500),
            builder: (_, v, c) => Transform.scale(scale: v, child: c),
            child: Image.asset(img('r/ho-cake')),
          ),
        ),
      ];
    }
    return [
      if (step == 0)
        Positioned(
          left: 0,
          right: 0,
          top: z.height * .17,
          height: z.height * .17,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, x) in _recipe.indexed)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: i < _i ? const Color(0xFFD9F8EC) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: i == _i ? const Color(0xFFFFCA48) : Colors.white, width: 4),
                  ),
                  child: Row(
                    children: [
                      Image.asset(img('r/ho-${x.$1}'), width: z.height * .1),
                      Text(app.store.num(i == _i ? x.$2 - _n : x.$2), style: disp(22)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      Positioned(
        left: (z.width - s) / 2,
        top: z.height * .66 - s / 2,
        width: s,
        height: s,
        child: Press(
          label: t('الوعاء', 'The bowl'),
          fx: Fx.drop,
          onTap: step == 1 ? _mix : null,
          child: Pulse(
            on: step == 1,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset(img('r/ho-bowl'))),
                if (step == 1)
                  Positioned(
                    left: s * .26,
                    top: -s * .06,
                    width: s * .5,
                    child: AnimatedRotation(
                      turns: _mixed.isEven ? .04 : -.04,
                      alignment: Alignment.bottomCenter,
                      duration: const Duration(milliseconds: 180),
                      child: Image.asset(img('r/ho-whisk')),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  void _mix() {
    setState(() => _mixed++);
    if (_mixed < 8) return;
    next();
    later(2700, () {
      app.sound.fx(Fx.ok);
      next();
    });
  }

  @override
  List<Thing> get things => step == 0
      ? [
          for (final x in ['milk', 'egg', 'butter', 'flour']) Thing(x, picture: 'r/ho-$x'),
        ]
      : const [];
  @override
  Widget? get tray => switch (step) {
    1 => _progress(_mixed / 8),
    3 => Row(
      children: [
        for (final k in _toppings)
          Expanded(
            child: Press(
              label: k,
              onTap: () => setState(() => _top = k),
              child: Container(
                height: double.infinity,
                margin: const EdgeInsets.all(2),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: _top == k ? const Color(0xFFD9F8EC) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _top == k ? good : Colors.white, width: 3),
                ),
                child: Image.asset(img('r/ho-$k')),
              ),
            ),
          ),
        const SizedBox(width: 6),
        RoundPic(picture: 'r/ui-check', size: 62, label: t('الكعكة جاهزة', 'The cake is ready'), onTap: () => _tops.isEmpty ? null : win()),
      ],
    ),
    _ => null,
  };
  @override
  void use(String thing) {
    final want = _recipe[_i];
    if (want.$1 != thing) return app.sound.fx(Fx.no);
    app.sound.fx(Fx.ok);
    setState(() {
      if (++_n == want.$2) {
        _i++;
        _n = 0;
      }
    });
    if (_i == _recipe.length) next();
  }
}

class PlantScreen extends StatefulWidget {
  const PlantScreen({super.key});
  @override
  State<PlantScreen> createState() => _PlantState();
}

class _PlantState extends PlayState<PlantScreen> {
  static const _steps = [
    ('r/ho-spade', 'احفري حفرة صغيرة', 'Dig a small hole', 3),
    ('r/ho-seeds', 'ضعي البذرة', 'Put the seed in', 1),
    ('r/ho-spade', 'غطيها بالتراب', 'Cover it with soil', 2),
    ('r/ho-can', 'اسقيها بالماء', 'Water it', 4),
    ('r/pr-1', 'انتظري الشمس', 'Let the sun shine', 3),
  ];
  static const _hues = [0.0, 55.0, -35.0, 100.0, -70.0, 170.0];
  int _n = 0, _kind = 0;
  @override
  String get id => 'plant';
  @override
  String get title => t('الزراعة', 'Planting');
  @override
  void init() {
    _n = 0;
    _kind = room.times('plant') % 6;
  }

  @override
  String get says => over ? t('كبرت زهرتك!', 'Your flower has grown!') : t(_steps[step].$2, _steps[step].$3);
  @override
  String get praise => t('من يزرع خيرا يحصد خيرا', 'Who plants good will harvest good');
  Widget _flower(int kind) => ColorFiltered(colorFilter: hueShift(_hues[kind % 6]), child: Image.asset(img('r/ho-flower')));
  @override
  List<Widget> stage(Size z) {
    final s = min(z.width, z.height) * .6, garden = room.garden;
    return [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [step == 4 || over ? const Color(0xFFFFE9A6) : const Color(0xFFA9E2FF), const Color(0xFFE6F8FF), const Color(0xFF8FD67B), const Color(0xFF5DB95A)],
              stops: const [0, .55, .56, 1],
            ),
          ),
        ),
      ),
      if (over)
        Positioned(
          left: 10,
          right: 10,
          top: z.height * .16,
          height: z.height * .4,
          child: LayoutBuilder(
            builder: (_, c) => Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              children: [
                for (final g in garden.length > 12 ? garden.skip(garden.length - 12) : garden)
                  SizedBox(width: c.maxWidth / 6, height: c.maxHeight / 2, child: _flower(g)),
              ],
            ),
          ),
        )
      else ...[
        if (step == 4)
          Positioned(
            right: 16,
            top: z.height * .14,
            width: z.width * .24,
            child: Floaty(child: Image.asset(img('r/dy-sun'))),
          ),
        Positioned(
          left: (z.width - s) / 2,
          top: z.height * .66 - s / 2,
          width: s,
          height: s,
          child: AnimatedScale(
            scale: step == 0 ? .35 + .22 * _n : 1,
            duration: const Duration(milliseconds: 250),
            child: Image.asset(
              img(switch (step) {
                0 || 1 || 2 => step == 2 && _n > 0 ? 'r/ho-mound' : 'r/ho-hole',
                3 => _n > 1 ? 'r/ho-sprout' : 'r/ho-mound',
                _ => _n > 1 ? 'r/ho-bud' : 'r/ho-sprout',
              }),
              gaplessPlayback: true,
            ),
          ),
        ),
      ],
    ];
  }

  @override
  List<Thing> get things => [Thing('tool', picture: _steps[step].$1, label: '${app.store.num(_n)} / ${app.store.num(_steps[step].$4)}')];
  @override
  void use(String thing) {
    app.sound.fx(step == 3 ? Fx.splash : Fx.pop);
    setState(() => _n++);
    if (_n < _steps[step].$4) return;
    _n = 0;
    if (step < 4) return next();
    room.grow(_kind);
    win();
  }
}

/// Turns the colours of a picture.
ColorFilter hueShift(double deg) {
  final a = deg * pi / 180, c = cos(a), s = sin(a);
  return ColorFilter.matrix([
    .213 + c * .787 - s * .213, .715 - c * .715 - s * .715, .072 - c * .072 + s * .928, 0, 0, //
    .213 - c * .213 + s * .143, .715 + c * .285 + s * .140, .072 - c * .072 - s * .283, 0, 0,
    .213 - c * .213 - s * .787, .715 - c * .715 + s * .715, .072 + c * .928 + s * .072, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

class SwimScreen extends StatefulWidget {
  const SwimScreen({super.key});
  @override
  State<SwimScreen> createState() => _SwimState();
}

/// Three lanes of water: collect ten starfish and swim around the jellyfish.
class _SwimState extends PlayState<SwimScreen> with SingleTickerProviderStateMixin {
  late final Ticker _tick = createTicker(_step);
  double _last = 0, _wait = 0, _x = 1;
  int _lane = 1, _got = 0;
  final _sea = <({double y, int lane, bool star})>[];
  static const _need = 10;

  @override
  String get id => 'swim';
  @override
  String get title => t('السباحة', 'Swimming');
  @override
  void init() {
    _got = 0;
    _sea.clear();
    _lane = 1;
    _wait = 0;
    if (!_tick.isActive) _tick.start();
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  void _step(Duration d) {
    final now = d.inMicroseconds / 1e6, dt = min(.05, max(0.0, now - _last));
    _last = now;
    if (over || !mounted) return;
    setState(() {
      _x += (_lane - _x) * min(1, dt * 11);
      _wait -= dt;
      if (_wait <= 0) {
        _wait = 1;
        _sea.add((y: -.1, lane: r.nextInt(3), star: r.nextDouble() < .78));
      }
      for (var i = _sea.length - 1; i >= 0; i--) {
        final a = _sea[i], y = a.y + dt * .3;
        if (y > .74 && y < .86 && (_x - a.lane).abs() < .45) {
          _sea.removeAt(i);
          if (a.star) {
            _got++;
            app.sound.fx(Fx.ok);
          } else {
            app.sound.fx(Fx.no);
          }
        } else if (y > 1.1) {
          _sea.removeAt(i);
        } else {
          _sea[i] = (y: y, lane: a.lane, star: a.star);
        }
      }
    });
    if (_got >= _need) win();
  }

  void _go(int l) {
    app.sound.fx(Fx.drop);
    _lane = l;
  }

  @override
  String get says => over ? t('سباحة رائعة!', 'Great swimming!') : t('اجمعي نجوم البحر وابتعدي عن القنديل', 'Collect the starfish, keep away from the jellyfish');
  @override
  String get praise => t('جمعت كل نجوم البحر', 'You collected all the starfish');
  @override
  Widget get background => const CustomPaint(painter: _Water(), child: SizedBox.expand());
  @override
  List<Widget> stage(Size z) {
    final s = min(z.width * .26, z.height * .2);
    Positioned at(double lane, double y, double k, Widget c) =>
        Positioned(left: z.width * (lane + .5) / 3 - s * k / 2, top: z.height * y - s * k / 2, width: s * k, height: s * k, child: c);
    return [
      if (!over)
        for (final a in _sea) at(a.lane.toDouble(), a.y, .8, Image.asset(img(a.star ? 'r/ho-star' : 'r/ho-jelly'))),
      at(_x, over ? .4 : .8, 1.25, Image.asset(img('r/ho-ring'))),
      at(_x, over ? .4 : .8, .82, Image.asset(img('r/ch-${app.store.look}-h'))),
      if (!over)
        for (var i = 0; i < 3; i++)
          Positioned(
            left: z.width / 3 * i,
            top: 0,
            bottom: 0,
            width: z.width / 3,
            child: Semantics(
              button: true,
              label: t('الطريق ${app.store.num(i + 1)}', 'Lane ${i + 1}'),
              child: GestureDetector(key: ValueKey('lane$i'), behavior: HitTestBehavior.opaque, onTap: () => _go(i)),
            ),
          ),
    ];
  }

  @override
  Widget get tray => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < _need; i++)
        Expanded(
          child: Opacity(opacity: i < _got ? 1 : .25, child: Image.asset(img('r/ho-star'))),
        ),
    ],
  );
}

class _Water extends CustomPainter {
  const _Water();
  @override
  void paint(Canvas canvas, Size z) {
    final all = Offset.zero & z;
    canvas.drawRect(
      all,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF7BE3F2), Color(0xFF2BA6DE)]).createShader(all),
    );
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < 3; i++) {
      for (var y = 0.0; y < z.height; y += 34) {
        canvas.drawLine(Offset(z.width / 3 * i, y), Offset(z.width / 3 * i, y + 14), line);
      }
    }
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: .25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 14; i++) {
      final o = Offset((i * 83.0) % z.width, z.height * ((i * .37) % 1));
      canvas.drawArc(Rect.fromCenter(center: o, width: 34, height: 14), .3, 2.5, false, wave);
    }
  }

  @override
  bool shouldRepaint(_Water old) => false;
}

// ---------------------------------------------------------------- tidying, the album, the gift

class TidyScreen extends StatefulWidget {
  const TidyScreen({super.key});
  @override
  State<TidyScreen> createState() => _TidyState();
}

/// Each piece goes back to its own place in the wardrobe, and she puts her pyjamas on.
class _TidyState extends PlayState<TidyScreen> {
  static const _places = [
    ('dupkao', 'التعليق', 'Hanger', 'd3'),
    ('bwft', 'الرف', 'Shelf', 'b1'),
    ('h', 'درج الحجاب', 'Hijabs', 'h2'),
    ('ncel', 'علبة الزينة', 'Jewellery', 'n1'),
    ('sg', 'الأحذية', 'Shoes', 's2'),
  ];
  late List<String> _list;
  int _at = 0, _miss = -1, _wrongs = 0;
  @override
  String get id => 'tidy';
  @override
  int get time => 4;
  @override
  String get title => t('أرتب الخزانة', 'Tidy the wardrobe');
  @override
  void init() {
    _at = 0;
    _miss = -1;
    final on = room.on;
    _list = [
      for (final e in on.entries)
        if (!'ry'.contains(e.key)) '${e.key}${e.value}',
    ];
    for (final x in ['b2', 'd1', 'h3', 'n1', 's1', 'k4', 'b3']) {
      if (_list.length < 6 && !_list.contains(x)) _list.add(x);
    }
    _list.shuffle(r);
  }

  @override
  String get says =>
      over ? t('خزانتي مرتبة!', 'My wardrobe is tidy!') : t('أين نضع ${pieceName(_list[_at], true)}؟', 'Where does it go: ${pieceName(_list[_at], false)}?');
  @override
  String get praise => t('كل شيء في مكانه، والآن وقت النوم', 'Everything is in its place, now it is bedtime');
  @override
  Widget? get background => over ? null : Image.asset(img('r/gr-closet'), fit: BoxFit.cover);
  @override
  List<Widget> stage(Size z) => over
      ? [
          whole(z, on: {'y': '1', if (room.on['r'] != null) 'r': room.on['r']!}, face: 'joy', height: .74),
        ]
      : [
          Positioned(
            left: z.width / 2 - z.width * .24,
            top: z.height * .56 - z.width * .24,
            width: z.width * .48,
            height: z.width * .48,
            child: Floaty(
              key: ValueKey(_at),
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .85), borderRadius: BorderRadius.circular(30)),
                child: Center(child: Piece(_list[_at])),
              ),
            ),
          ),
        ];
  @override
  Widget get tray => Row(
    children: [
      for (final (i, p) in _places.indexed)
        Expanded(
          child: Shake(
            times: i == _miss ? _wrongs : 0,
            child: Press(
              label: t(p.$2, p.$3),
              onTap: () => _put(i),
              child: Container(
                margin: const EdgeInsets.all(2),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    Expanded(
                      child: Opacity(opacity: .8, child: Center(child: Piece(p.$4))),
                    ),
                    SizedBox(
                      height: 26,
                      child: FitText(t(p.$2, p.$3), lines: 1, max: 14, min: 6, style: (z) => disp(z, w: FontWeight.w600, h: 1.1)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
  void _put(int i) {
    if (!_places[i].$1.contains(_list[_at][0])) {
      app.sound.fx(Fx.no);
      return setState(() {
        _miss = i;
        _wrongs++;
      });
    }
    app.sound.fx(Fx.ok);
    if (_at < _list.length - 1) return setState(() => _at++);
    room.on = {'y': '1', if (room.on['r'] != null) 'r': room.on['r']!};
    win();
  }
}

class AlbumScreen extends StatelessWidget {
  const AlbumScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, room = Room(app.store), l = room.album.reversed.toList();
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(title: t('ألبوم الصور', 'Photo album')),
                Expanded(
                  child: l.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Expanded(child: Floaty(child: Image.asset(img('r/dy-frame')))),
                              Text(
                                t('ألبسي البنت ثم اضغطي على الكاميرا في غرفتها', 'Dress her, then tap the camera in her room'),
                                textAlign: TextAlign.center,
                                style: disp(22),
                              ),
                            ],
                          ),
                        )
                      : Pages(
                          count: l.length,
                          tile: isShort(context) ? const Size(86, 120) : const Size(100, 146),
                          maxCols: 4,
                          tall: 1.45,
                          item: (_, i) => Press(
                            label: t('صورة ${app.store.num(i + 1)}', 'Photo ${i + 1}'),
                            onTap: () {
                              room.on = l[i].$1;
                              Navigator.pop(context);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white, width: 6),
                                image: DecorationImage(image: AssetImage(img(roomPicture(l[i].$2))), fit: BoxFit.cover),
                              ),
                              child: Center(child: Doll(l[i].$1, face: 'joy', small: true)),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GiftBoxScreen extends StatefulWidget {
  const GiftBoxScreen({super.key});
  @override
  State<GiftBoxScreen> createState() => _GiftBoxState();
}

/// The new piece of the day.
class _GiftBoxState extends State<GiftBoxScreen> {
  String? _new;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, room = Room(app.store), x = _new;
    return Scaffold(
      body: Sky(
        scene: true,
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                TopBar(title: t('هدية اليوم', 'Today\'s gift')),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (x != null) const Positioned.fill(child: Confetti()),
                      Padding(
                        padding: const EdgeInsets.all(40),
                        child: x == null
                            ? Press(
                                label: t('افتحي الهدية', 'Open the gift'),
                                onTap: () {
                                  if (!room.giftDue) return;
                                  app.sound.fx(Fx.clap);
                                  setState(() => _new = room.takeGift());
                                },
                                child: Floaty(amount: 12, tilt: .08, child: Image.asset(img('r/ui-gift'))),
                              )
                            : TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 900),
                                curve: Curves.elasticOut,
                                builder: (_, v, c) => Transform.scale(scale: v, child: c),
                                child: Panel(child: Piece(x)),
                              ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: x == null
                      ? Text(t('اضغطي على الهدية لتفتحيها', 'Tap the gift to open it'), textAlign: TextAlign.center, style: disp(24))
                      : Column(
                          children: [
                            Text(t('قطعة جديدة: ${pieceName(x, true)}', 'A new piece: ${pieceName(x, false)}'), textAlign: TextAlign.center, style: disp(24)),
                            const SizedBox(height: 12),
                            BigButton(
                              text: t('البسيها الآن', 'Wear it now'),
                              picture: 'r/ui-check',
                              onTap: () {
                                room.wear(x);
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
