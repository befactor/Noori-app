import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/room.dart';
import '../core/sound.dart';
import '../core/teacher.dart';
import '../core/theme.dart';
import '../widgets/decor.dart';
import '../widgets/doll.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'room.dart';
import 'room_base.dart';
import 'room_cook.dart';
import 'room_plant.dart';
import 'room_swim.dart';
import 'sports.dart' show starPath;
import 'stories.dart';

export 'room_base.dart' show Thing;
export 'room_cook.dart' show CookScreen;
export 'room_plant.dart' show PlantScreen, hueShift;
export 'room_swim.dart' show SwimScreen;
export 'room_tidy.dart' show TidyScreen;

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
    // the ones that are played with the hands come first
    final rest = [
      for (final k in ['cook', 'swim', 'plant']) roomHobbies.firstWhere((x) => x.$1 == k),
      ...roomPlays.where((x) => x != today),
      ...roomHobbies.where((x) => x.$1 == 'sew' || x.$1 == 'read'),
    ];
    void open(String k) => Navigator.push(context, rise<String>(roomPlay(k))).then((next) {
      if (!context.mounted) return;
      // the next step of the day was asked for: the room opens it
      next == null ? setState(() {}) : Navigator.pop(context, next);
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
                          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF2A5), sun]),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const Color(0xFFFFFADE), width: 4),
                          boxShadow: const [BoxShadow(color: Color(0xFFB56737), offset: Offset(0, 5))],
                        ),
                        child: Row(
                          children: [
                            Image.asset(img(today.$4), width: short ? 72 : 96, fit: BoxFit.contain),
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
                              Floaty(
                                amount: 3,
                                child: Image.asset(img('r/ui-gift'), width: short ? 54 : 70, fit: BoxFit.contain),
                              ),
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
                          color: room.did(x.$1) ? const Color(0xFFE1FAEC) : const Color(0xFFFFF9E7),
                          padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
                          radius: 24,
                          edge: room.did(x.$1) ? good : null,
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.asset(img(x.$4), fit: BoxFit.contain),
                                    if (room.did(x.$1)) PositionedDirectional(top: 1, end: 1, child: Image.asset(img('r/ui-check'), width: 21, height: 21)),
                                  ],
                                ),
                              ),
                              SizedBox(height: 34, child: FitText(t(x.$2, x.$3), lines: 2, max: 17, min: 8, style: (z) => disp(z, h: 1.1))),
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
  @override
  String? get line => const ['meal0', 'meal0b', 'meal1', 'meal2'][step];
  @override
  List<String> get endLines => [roomLines['meal3']!, 'أحسنت'];
  @override
  Offset aim(String thing, Size z) => step < 2 ? Offset(z.width * .5, z.height * .8) : mouthIn(z);
  @override
  double landing(String thing) => step < 2 ? .8 : .3;
  @override
  Widget get background => Image.asset(img('r/br-kitchen'), fit: BoxFit.cover);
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
  String? get hinted => _all >= 6 ? null : super.hinted;
  @override
  String get says => over
      ? t('شبعت، الحمد لله!', 'I am full, alhamdulillah!')
      : switch (step) {
          0 => g('نغسل يديها بالصابون', 'نغسل يديه بالصابون', 'Wash her hands with soap', 'Wash his hands with soap'),
          1 => g('ثم نجفف يديها', 'ثم نجفف يديه', 'Then dry them'),
          2 => t('ماذا نقول قبل الأكل؟', 'What do we say before we eat?'),
          _ => g('أطعميها لقمة لقمة', 'أطعمه لقمة لقمة', 'Feed her bite by bite', 'Feed him bite by bite'),
        };
  @override
  String get praise => g(
    'أكلت طعاما طيبا، وقالت: الحمد لله',
    'أكل البطل طعاما طيبا، وقال: الحمد لله',
    'She ate well and said alhamdulillah',
    'He ate well and said alhamdulillah',
  );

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
    if (_all >= 6 && !over)
      Positioned(
        left: z.width * .14,
        right: z.width * .14,
        bottom: 8,
        child: TapHint(
          child: Pulse(
            child: BigButton(text: t('الحمد لله', 'Alhamdulillah'), picture: 'r/hb-dua', height: isShort(context) ? 52 : 62, onTap: win),
          ),
        ),
      ),
  ];
  @override
  List<Thing> get things => step < 2
      ? [
          Thing('soap', picture: 'r/dy-soap', label: t('الصابون', 'Soap'), off: step == 1, next: step == 0),
          Thing('towel', picture: 'r/dy-towel', label: t('المنشفة', 'Towel'), off: step == 0, next: step == 1),
        ]
      : [
          for (final (i, f) in _food.indexed)
            Thing('$i', picture: f, label: t(_foods[f]!.$1, _foods[f]!.$2), off: _chew, gone: _bites[i] >= 3, scale: 1 - .16 * _bites[i]),
        ];
  @override
  Widget? get tray => step == 2 ? one(t('بسم الله', 'Bismillah'), next, picture: 'r/hb-dua') : null;

  @override
  void use(String thing, Offset at) {
    final z = sceneSize;
    if (step < 2) {
      step == 0
          ? (app.sound
              ..fx(Fx.soap)
              ..fx(Fx.water))
          : app.sound.fx(Fx.ok);
      bits(Offset(z.width * .5, z.height * .82), step == 0 ? Bit.bubble : Bit.star, step == 0 ? 26 : 9, spread: 70);
      return next();
    }
    if (_chew) return;
    final i = int.parse(thing);
    app.sound.fx(i == 3 ? Fx.drop : Fx.pop);
    bits(mouthIn(z), i == 3 ? Bit.drop : Bit.crumb, 6, spread: 12);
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

/// The prayer is one step of the day, not a lesson: the child stands on the rug and prays, and the pictures go by themselves.
/// Wudu and the steps of the prayer are taught in a game of their own ([SalahScreen] in salah.dart).
class _PrayTogetherState extends PlayState<PrayTogether> {
  static const _poses = 7;
  late final _p = roomPrayers[widget.time];
  int _i = 0;
  String _picture(int pose) => 'r/ps-$pose-${boy ? 'b' : 'g'}';
  @override
  String get id => 'pray${widget.time}';
  @override
  String? get line => step == 0 ? 'pray0' : null;
  @override
  List<String> get endLines => const ['تقبل الله صلاتك'];
  @override
  int get time => widget.time;
  @override
  bool get again => false;
  @override
  String get title => t(_p.$1, _p.$2);

  /// Only the name of the prayer: 'الفجر'.
  String get _name => _p.$1.split(' ').last;
  @override
  void init() => _i = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (var i = 1; i <= _poses; i++) {
      precacheImage(AssetImage(img(_picture(i))), context);
    }
  }

  @override
  String get says => over
      ? t('تقبل الله صلاتك!', 'May Allah accept your prayer!')
      : step == 0
      ? t('حان وقت ${_p.$1}', 'It is time for ${_p.$2}')
      : t('نصلي $_name في وقتها', 'We pray ${_p.$2} on time');
  @override
  String get praise => t('صليت $_name في وقتها', 'You prayed ${_p.$2} on time');
  @override
  List<Widget> stage(Size z) => step == 0 ? [whole(z)] : [center(z, _picture(over ? _poses : _i + 1), size: over ? .8 : .94, y: over ? .4 : .56)];
  @override
  Widget get tray => step == 0 ? one(t('هيا نصلي', 'Let\'s pray'), _pray, picture: 'r/rt-pray') : progress((_i + 1) / _poses);

  void _pray() {
    app.sound.fx(Fx.ok);
    next();
    for (var i = 1; i <= _poses; i++) {
      later(i * 1250, () => i == _poses ? win() : setState(() => _i = i));
    }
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
  String get title => g('ننظف أسنانها', 'ننظف الأسنان', 'Brush her teeth', 'Brush his teeth');
  @override
  String? get line => 'teeth$step';
  final _foam = <Offset>[];
  @override
  void init() => _foam.clear();
  @override
  void rubbing(double part) {
    final at = toolAt, z = sceneSize;
    if (at != null && (at - mouthIn(z)).distance < z.width * .13 && _foam.length < 40 && r.nextInt(3) == 0) {
      setState(() => _foam.add(Offset((at.dx + r.nextDouble() * 20 - 10) / z.width, (at.dy + r.nextDouble() * 14 - 7) / z.height)));
    }
  }

  @override
  Offset aim(String thing, Size z) => mouthIn(z);
  @override
  Widget get background => Image.asset(img('r/br-bath'), fit: BoxFit.cover);
  @override
  String get says => over
      ? t('أسناني نظيفة وتلمع!', 'My teeth are clean and shiny!')
      : step == 0
      ? g('حركي الفرشاة على أسنانها', 'حرك الفرشاة على أسنانه', 'Move the brush over her teeth', 'Move the brush over his teeth')
      : t('والآن المضمضة بالماء', 'Now rinse with water');
  @override
  String get praise => t('ابتسامة نظيفة تفرح كل من يراها', 'A clean smile makes everyone happy');
  @override
  Fx get rubFx => Fx.brush;
  @override
  Rub? get rub => step == 0 ? Rub('r/dy-brush', mouth, .3, 5) : null;
  @override
  void rubDone() => next();
  @override
  List<Widget> stage(Size z) => [
    big(z, face: over ? 'joy' : 'teeth'),
    if (!over)
      for (final f in _foam) foam(z, f),
  ];
  @override
  List<Thing> get things => [Thing('w', picture: 'r/dy-water', label: t('الماء', 'Water'), next: true)];
  @override
  void use(String thing, Offset at) {
    app.sound.fx(Fx.water);
    bits(mouthIn(sceneSize), Bit.bubble, 18);
    setState(_foam.clear);
    later(700, win);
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
  String? get line => 'sleep$step';
  @override
  List<String> get endLines => [roomLines['sleep2']!];
  @override
  String get says => over
      ? g('تصبحين على خير!', 'تصبح على خير!', 'Good night!')
      : step == 0
      ? t('نقول معا دعاء النوم', 'Let\'s say the bedtime dua')
      : g('أطفئي المصباح لتنام', 'أطفئ المصباح لينام', 'Tap the lamp to turn it off');
  @override
  String get praise => g(
    'نامت البنت مبكرا، وغدا يوم جميل',
    'نام البطل مبكرا، وغدا يوم جميل',
    'She went to bed early, and tomorrow is a lovely day',
    'He went to bed early, and tomorrow is a lovely day',
  );
  @override
  Widget get background => const ColoredBox(color: Color(0xFF2B2A4A));
  Rect _bed(Size z) => cover(z, ratio: boy ? .75 : .8, x: .8, y: .3);
  Rect _lamp(Size z) {
    final b = _bed(z);
    return Rect.fromCenter(center: b.topLeft + Offset(b.width * (boy ? .65 : .6), b.height * (boy ? .27 : .33)), width: b.width * .34, height: b.width * .34);
  }

  @override
  List<Widget> stage(Size z) => [
    coverPicture(boy ? 'r/br-bed' : 'r/dy-bed', _bed(z)),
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
      Positioned.fromRect(
        rect: _lamp(z),
        child: Press(
          label: t('المصباح', 'The lamp'),
          onTap: win,
          child: const TapHint(
            child: Pulse(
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
  String? get line => step == 0 ? 'comb' : null;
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
  Fx get rubFx => Fx.brush;
  @override
  Rub? get rub => step == 0 ? const Rub('r/dy-hairbrush', Offset(.5, .42), .42, 7) : null;
  @override
  void rubbing(double part) {
    if (part > .5 && !_joy) setState(() => _joy = true);
    if (toolAt != null && r.nextInt(10) == 0) bits(toolAt!, Bit.star, 3);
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
                          border: Border.all(color: _on['r'] == '$i' ? good : goldLine, width: 3),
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
  String? get line => const ['wash0', 'wash1', null, 'wash3', 'wash4'][step];
  @override
  Offset aim(String thing, Size z) => step == 3 ? Offset(z.width * (.1 + .2 * _clothes.indexOf(thing)), z.height * .54) : Offset(z.width * .5, z.height * .66);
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
  void rubbing(double part) {
    _flat = part;
    if (toolAt != null && r.nextInt(6) == 0) bits(toolAt!, Bit.steam, 2);
  }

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
                    Positioned.fill(child: Image.asset(img('r/dy-washer'), fit: BoxFit.contain)),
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
                                Positioned(
                                  left: s * const [.02, .09, .06][i],
                                  top: s * const [.08, .02, .11][i],
                                  width: s * .15,
                                  height: s * .15,
                                  child: Piece(x),
                                ),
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
        Positioned(
          right: 10,
          top: z.height * .14,
          width: z.width * .2,
          child: Image.asset(img('r/dy-sun'), fit: BoxFit.contain),
        ),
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
    for (var i = 1; i < 6; i++) {
      later(i * 430, () => bits(Offset(sceneSize.width * .5, sceneSize.height * .3), Bit.bubble, 6, spread: 60));
    }
    later(1300, () => app.sound.fx(Fx.splash));
    later(2600, () {
      _spin = false;
      next();
    });
  }

  @override
  void use(String thing, Offset at) {
    app.sound.fx(step == 1 ? Fx.drop : Fx.pop);
    bits(at, step == 1 ? Bit.bubble : Bit.star, step == 1 ? 16 : 6);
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
  String? get line => 'sky';
  @override
  String? get hinted => _w.$4.where((x) => !_got.contains(x)).firstOrNull;
  @override
  double landing(String thing) => 1.3;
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
      child: Floaty(child: Image.asset(img('r/dy-${_w.$1}'), fit: BoxFit.contain)),
    ),
    whole(z, on: _on, face: over || _got.isNotEmpty ? 'joy' : '', x: over ? .36 : .5, height: over ? .74 : .84),
  ];
  @override
  List<Thing> get things => [for (final x in _choice) Thing(x, piece: x, gone: _got.contains(x))];
  @override
  void use(String thing, Offset at) {
    if (!_w.$4.contains(thing)) {
      return refuse(thing, t('${pieceName(thing, true)} ليوم آخر. ماذا يناسب هذا الجو؟', 'That is for another day. What suits this weather?'));
    }
    cheer(at);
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
  final on = {...s.outdoors('8')};
  return [
    Positioned(
      right: z.width * .02,
      top: z.height * .16,
      height: z.height * .5,
      child: Image.asset(img('r/ed-visit'), fit: BoxFit.contain),
    ),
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
  String? get line => step < 3 ? 'gift$step' : null;
  @override
  String get title => t('هدية لجدتي', 'A gift for grandma');
  @override
  String get says => over
      ? t('هذه لك يا جدتي!', 'This is for you, grandma!')
      : switch (step) {
          0 => t('ماذا نهدي جدتي؟', 'What shall we give grandma?'),
          1 => g('ضعي الهدية في العلبة', 'ضع الهدية في العلبة', 'Put it in the box'),
          2 => g('اختاري ورق التغليف', 'اختر ورق التغليف', 'Choose the paper'),
          3 => g('اختاري الشريط', 'اختر الشريط', 'Choose the ribbon'),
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
  Widget? get tray => step == 4 ? one(g('أعطيها لجدتي', 'أعطها لجدتي', 'Give it to grandma'), win, picture: 'r/ui-gift') : null;
  @override
  void use(String thing, Offset at) {
    cheer(at);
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
          if (bow != null)
            Positioned(
              left: s * .24,
              top: s * -.04,
              width: s * .52,
              height: s * .4,
              child: Image.asset(img('r/dy-bow$bow'), fit: BoxFit.contain),
            ),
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
  String? get line => 'tea';
  @override
  Offset aim(String thing, Size z) {
    final s = min(z.width * .92, z.height * .8),
        at = switch (thing) {
          'pot' => Offset(_cups == 0 ? .3 : .64, .22),
          'sugar' => const Offset(.16, .6),
          'mint' => const Offset(.84, .6),
          _ => const Offset(.5, .7),
        };
    return Offset((z.width - s) / 2, z.height * .56 - s / 2) + at * s;
  }

  @override
  double landing(String thing) => 1;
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
      ? g('صبي الشاي في الكأسين', 'صب الشاي في الكأسين', 'Pour the tea into the two glasses')
      : g('أضيفي السكر والنعناع والمعمول', 'أضف السكر والنعناع والمعمول', 'Add the sugar, the mint and the maamoul');
  @override
  String get praise => t('قدمت الشاي لجدتك بأدب، فدعت لك', 'You served grandma politely, and she made dua for you');
  Widget _set() => LayoutBuilder(
    builder: (_, c) {
      final s = c.biggest.shortestSide;
      Widget at(double x, double y, double w, String p) => Positioned(
        left: s * x,
        top: s * y,
        width: s * w,
        height: s * w,
        child: Image.asset(img(p), fit: BoxFit.contain),
      );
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
    Thing('pot', picture: 'r/dy-pot', label: t('الشاي', 'Tea'), gone: _cups > 1, count: 2 - _cups, next: _cups < 2),
    for (final (k, ar, en) in const [('sugar', 'السكر', 'Sugar'), ('mint', 'النعناع', 'Mint'), ('maamoul', 'المعمول', 'Maamoul')])
      Thing(k, picture: 'r/dy-$k', label: t(ar, en), off: _cups < 2, gone: _added.contains(k)),
  ];
  @override
  Widget? get tray => _ready ? one(g('قدميه لجدتي باليمين', 'قدمه لجدتي باليمين', 'Serve it with your right hand'), win, picture: 'r/dy-tea') : null;
  @override
  void use(String thing, Offset at) {
    app.sound.fx(thing == 'pot' ? Fx.drop : Fx.ok);
    bits(aim(thing, sceneSize), thing == 'pot' ? Bit.steam : Bit.star, 7);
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
  String? get line => 'rab';
  @override
  Offset aim(String thing, Size z) => Offset(z.width * .5, z.height * .62);
  @override
  String get title => t('أرنبي الصغير', 'My little rabbit');
  @override
  void init() {
    _done.clear();
    _face = '';
  }

  @override
  double landing(String thing) => .7;

  @override
  String get says => over
      ? g('نام الأرنب، اخفضي صوتك', 'نام الأرنب، اخفض صوتك', 'He is asleep, shh')
      : g('أطعمي الأرنب واسقيه ومشطي فراءه', 'أطعم الأرنب واسقه ومشط فراءه', 'Feed the rabbit, give him water and brush him');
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
              child: Image.asset(img('r/dy-rab$_face'), gaplessPlayback: true, fit: BoxFit.contain),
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
  void use(String thing, Offset at) {
    final x = _care.firstWhere((x) => x.$1 == thing);
    cheer(at);
    setState(() {
      _done.add(thing);
      _face = x.$4;
    });
    talk(g(x.$5, x.$5.replaceFirst('اخفضي', 'اخفض'), x.$6));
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
  late List<String> _d;
  String? _set;
  bool _new = false;
  @override
  String get id => 'deco';
  @override
  String? get line => 'deco';
  @override
  String get title => t('أزين غرفتي', 'Decorate my room');
  @override
  void init() {
    _d = room.decor.where(decorPieces.containsKey).toList();
    _set = room.decorSetId;
  }

  @override
  String get says => over ? t('ما أجمل غرفتنا!', 'Our room is so lovely!') : g('اختاري زينة غرفتك', 'اختر زينة غرفتك', 'Choose your room\'s decorations');
  @override
  String get praise => t('زينت الغرفة، وستبقى الزينة فيها', 'The decorations will stay in the room');

  bool _is(DecorSet s) => s.$4.length == _d.length && s.$4.every(_d.contains);

  /// One touch puts a whole matched set, a second touch takes it off.
  void _whole(DecorSet s) => setState(() {
    final off = _is(s);
    _d = off ? [] : [...s.$4];
    _set = off ? null : s.$1;
    _new = !off;
    app.sound.fx(off ? Fx.tap : Fx.ok);
  });

  /// One piece takes the place of the piece that stood there.
  void _one(String k) => setState(() {
    _new = false;
    if (!_d.remove(k)) _d = [..._d.where((x) => decorPieces[x]!.$1 != decorPieces[k]!.$1), k];
    app.sound.fx(Fx.tap);
  });

  @override
  Widget? get background => over ? null : const SizedBox();

  /// While choosing, the whole room is seen.
  @override
  List<Widget> stage(Size z) => [
    if (!over)
      Positioned(
        left: 0,
        right: 0,
        top: 58,
        bottom: 0,
        child: Center(
          child: AspectRatio(
            aspectRatio: .75,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(img(roomPicture(time, boy)), fit: BoxFit.cover),
                  RoomDecor(_d, set: _set, boy: boy, arriving: _new),
                ],
              ),
            ),
          ),
        ),
      ),
    if (over)
      Positioned.fill(
        child: RoomDecor(_d, set: _set, boy: boy),
      ),
    if (over) whole(z, face: 'joy', height: .7),
  ];
  @override
  double trayHeight(bool short) => short ? 206 : 268;
  Widget _pick({required bool on, required String label, required VoidCallback onTap, required Widget child}) => Expanded(
    child: Padding(
      padding: const EdgeInsets.all(2.5),
      child: Press(
        label: label,
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFDFF7E4) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: on ? good : goldLine, width: 3),
          ),
          child: child,
        ),
      ),
    ),
  );
  @override
  Widget get tray {
    final all = boy ? decorHis : decorHers;
    return Column(
      children: [
        Expanded(
          flex: 7,
          child: Row(
            children: [
              for (final s in decorSets(boy))
                _pick(
                  on: _is(s),
                  label: t(s.$2, s.$3),
                  onTap: () => _whole(s),
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final k in s.$4.skip(s.$4.length - 3))
                              Flexible(
                                child: DecorPiece(k, set: s.$1, boy: boy),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 22, child: FitText(t(s.$2, s.$3), lines: 1, max: 16, min: 8, style: (z) => disp(z, h: 1.2))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        for (final row in [all.take(7), all.skip(7)])
          Expanded(
            flex: 5,
            child: Row(
              children: [
                for (final k in row)
                  _pick(
                    on: _d.contains(k),
                    label: k,
                    onTap: () => _one(k),
                    child: DecorPiece(k, set: _set, boy: boy),
                  ),
                if (row.length < 7) const Spacer(),
              ],
            ),
          ),
        const SizedBox(height: 4),
        BigButton(
          text: t('تم', 'Done'),
          height: 46,
          onTap: () {
            room.decorate(_d, _set);
            win();
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- the five hobbies

class SewScreen extends StatefulWidget {
  const SewScreen({super.key});
  @override
  State<SewScreen> createState() => _SewState();
}

class _SewState extends PlayState<SewScreen> {
  static const _shapes = [
    [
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
    ],
    [
      Offset(50, 12),
      Offset(61, 38),
      Offset(89, 40),
      Offset(67, 58),
      Offset(75, 86),
      Offset(50, 70),
      Offset(25, 86),
      Offset(33, 58),
      Offset(11, 40),
      Offset(39, 38),
    ],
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
  Widget get background => Image.asset(img('r/hb-sew-bg'), fit: BoxFit.cover);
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
                    child: IgnorePointer(child: Image.asset(img('r/ho-needle'), fit: BoxFit.contain)),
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
  String get says => over ? app.content.storiesIn(app.store.isAr)[_story].title : t('ماذا حدث أولا؟ ثم ماذا؟', 'What came first? And then?');
  @override
  String get praise => t('رتبت القصة كما حدثت', 'You put the story in order');
  @override
  Widget get background => Image.asset(img('r/hb-read-bg'), fit: BoxFit.cover);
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
  Widget get tray =>
      one(t('اقرئي القصة كلها', 'Read the whole story'), () => Navigator.push(context, rise<void>(BookScreen.story(_story))), picture: 'n/ic-stories');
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

// ---------------------------------------------------------------- the album, the gift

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
                              Expanded(
                                child: Floaty(child: Image.asset(img('r/dy-frame'), fit: BoxFit.contain)),
                              ),
                              Text(
                                t('ألبسي البنت ثم اضغطي على الكاميرا في غرفتها', 'Dress her, then tap the camera in her room'),
                                textAlign: TextAlign.center,
                                style: white(22),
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
                                image: DecorationImage(image: AssetImage(img(roomPicture(l[i].$2, false))), fit: BoxFit.cover),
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

/// The piece of the week: she chooses one of three.
class _GiftBoxState extends State<GiftBoxScreen> {
  late final App _app = App.read(context);
  late final Room _room = Room(_app.store);
  late final List<String> _choice = _room.giftDue ? _room.closed.take(3).toList() : const [];
  String? _new;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _app.teacher.say([roomLines['box']!]);
    });
  }

  void _take(String x) {
    if (_new != null || !_room.giftDue) return;
    _app.sound.fx(Fx.clap);
    _app.teacher.praise();
    _room.takeGift(x);
    setState(() => _new = x);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, x = _new, short = isShort(context);
    return Scaffold(
      body: Sky(
        scene: true,
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                TopBar(title: t('هدية الأسبوع', 'This week\'s gift')),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Bubble(
                    x == null
                        ? t('اختاري قطعة واحدة لهذا الأسبوع', 'Choose one piece for this week')
                        : t('قطعة جديدة: ${pieceName(x, true)}! نختار غيرها الأسبوع القادم', 'A new piece: ${pieceName(x, false)}! The next one is next week'),
                  ),
                ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (x != null) const Positioned.fill(child: Confetti()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                        child: x == null
                            ? Row(
                                children: [
                                  for (final (i, id) in _choice.indexed)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 5),
                                        child: TapHint(
                                          on: i == 0,
                                          child: Press(
                                            label: pieceName(id, app.store.isAr),
                                            onTap: () => _take(id),
                                            child: Floaty(
                                              amount: 4,
                                              period: Duration(milliseconds: 2400 + 300 * i),
                                              child: Panel(
                                                padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                                                color: const Color(0xFFFFF6D8),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    AspectRatio(aspectRatio: 1, child: Piece(id)),
                                                    SizedBox(
                                                      height: 46,
                                                      child: FitText(
                                                        pieceName(id, app.store.isAr),
                                                        lines: 2,
                                                        max: 17,
                                                        min: 8,
                                                        style: (z) => disp(z, w: FontWeight.w600, h: 1.2),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              )
                            : Padding(
                                padding: const EdgeInsets.all(24),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: 1),
                                  duration: const Duration(milliseconds: 900),
                                  curve: Curves.elasticOut,
                                  builder: (_, v, c) => Transform.scale(scale: v, child: c),
                                  child: Panel(child: Piece(x)),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                if (x != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(18, 0, 18, short ? 12 : 22),
                    child: TapHint(
                      child: BigButton(
                        text: t('البسيها الآن', 'Wear it now'),
                        picture: 'r/ui-check',
                        height: short ? 60 : 76,
                        onTap: () {
                          _room.wear(x);
                          Navigator.pop(context);
                        },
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
