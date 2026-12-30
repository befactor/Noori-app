import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/clothes.dart';
import '../core/room.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/decor.dart';
import '../widgets/doll.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'room.dart';
import 'room_base.dart';
import 'room_play.dart';

const _times = [
  ('الصباح', 'Morning', 'r/pr-0'),
  ('الظهر', 'Noon', 'r/pr-1'),
  ('العصر', 'Afternoon', 'r/pr-2'),
  ('المغرب', 'Evening', 'r/pr-3'),
  ('الليل', 'Night', 'r/pr-4'),
];

/// The screen of a step of the day.
Widget dayStep(String key) {
  final n = int.tryParse(key[key.length - 1]) ?? 0;
  return switch (key) {
    'bwake' => const WakeScreen(),
    'bwash' => const FaceScreen(),
    'bbag' => const BagScreen(),
    'bschool' => const SchoolScreen(),
    'bball' => const BallScreen(),
    'closet' => const TidyScreen(),
    'sleep' => const SleepScreen(),
    'cook' || 'plant' || 'swim' || 'rab' || 'tea' || 'gift' || 'comb' || 'wash' || 'sky' || 'deco' || 'sew' || 'read' => roomPlay(key),
    _ when key.startsWith('pray') => PrayTogether(n),
    _ when key.startsWith('meal') => MealScreen(n),
    _ when key.startsWith('teeth') => TeethScreen(n),
    _ when key.startsWith('gwear') => WardrobeScreen(n),
    _ => DressScreen(n),
  };
}

/// What comes after the step [key]: the next step of the same time, or the next time of the day as 'time:1'.
/// [now] is the time that is open in the room: the tea and the gift can be in two of them.
DayStep? stepAfter(Room room, String key, [int? now]) {
  bool at(int i) => room.day[i].any((x) => x.$1 == key);
  final time = now != null && at(now) ? now : [0, 1, 2, 3, 4].firstWhere(at, orElse: () => -1);
  if (time < 0) return null;
  final next = room.nextStep(time, key);
  if (next != null) return next;
  return time == 4 ? null : ('time:${time + 1}', _times[time + 1].$3, _times[time + 1].$1, _times[time + 1].$2);
}

/// "My room": the child's day step by step, from waking up to going to sleep.
class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key, this.time});
  final int? time;
  @override
  State<RoomScreen> createState() => _RoomState();
}

class _RoomState extends State<RoomScreen> {
  late final App _app = App.read(context);
  late final Room _room = Room(_app.store);
  late int _time = Room.now = widget.time ?? roomTimeAt(_app.store.hour);
  String? _says;
  bool _hop = false;
  int _touch = 0;
  late final _love = [
    ('هيا نلعب معا!', 'Let\'s play together!'),
    (_room.boy ? 'شكرا لأنك تعتني بي' : 'شكرا لأنك تعتنين بي', 'Thank you for looking after me'),
    ('ما أجمل هذا اليوم!', 'What a lovely day!'),
    (_room.boy ? 'أنت صديقي المفضل' : 'أنت صديقتي المفضلة', 'You are my best friend'),
  ];

  void _go(int time) => setState(() {
    _time = Room.now = time;
    _says = null;
  });

  /// After a step its last page can ask for the next one, or for the next time of the day.
  Future<void> _open(String key) async {
    String? k = key;
    while (k != null && mounted) {
      if (k.startsWith('time:')) {
        return _go(int.parse(k.substring(5)));
      }
      // her activity of the day is on the page of all activities
      final plays = !_room.boy && _time == 2 && k == _room.todayPlay.$1;
      k = await Navigator.push(context, rise<String>(plays ? const PlaysScreen() : dayStep(k)));
    }
    if (mounted) setState(() => _says = null);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), steps = _room.day[_time], next = _room.nextStep(_time);
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(
                  title: t('غرفتي', 'My room'),
                  end: _room.boy
                      ? null
                      : RoundPic(
                          picture: 'r/dy-frame',
                          size: short ? 48 : 56,
                          label: t('ألبوم الصور', 'Photo album'),
                          onTap: () => Navigator.push(context, rise<void>(const AlbumScreen())).then((_) {
                            if (mounted) setState(() {});
                          }),
                        ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: indigo.withValues(alpha: .93), borderRadius: BorderRadius.circular(22)),
                  child: Row(
                    children: [
                      for (final (i, x) in _times.indexed)
                        Expanded(
                          child: Press(
                            label: t(x.$1, x.$2),
                            onTap: () => _go(i),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  height: short ? 40 : 58,
                                  width: double.infinity,
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(color: i == _time ? sun : Colors.transparent, borderRadius: BorderRadius.circular(17)),
                                  child: short
                                      ? Image.asset(img(x.$3), fit: BoxFit.contain)
                                      : Column(
                                          children: [
                                            Expanded(child: Image.asset(img(x.$3), fit: BoxFit.contain)),
                                            SizedBox(
                                              height: 18,
                                              child: FitText(
                                                t(x.$1, x.$2),
                                                lines: 1,
                                                max: 13,
                                                min: 8,
                                                style: (z) => disp(z, color: i == _time ? ink : Colors.white, w: FontWeight.w600, h: 1.2),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                                if (_room.nextStep(i) == null) Positioned(right: 0, top: -4, child: Image.asset(img('r/ui-check'), width: 22)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: _scene(app, next)),
                ),
                // the steps of this time, small; the one that comes next is the big button
                Container(
                  margin: EdgeInsets.fromLTRB(10, short ? 6 : 8, 10, 0),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xEA261E5E), borderRadius: BorderRadius.circular(26)),
                  child: Column(
                    spacing: 4,
                    children: [
                      for (var row = 0; row < steps.length; row += _cols(steps.length))
                        SizedBox(
                          height: short ? 48 : 64,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [for (final (i, x) in steps.indexed.skip(row).take(_cols(steps.length))) Flexible(child: _step(app, i, x, x == next))],
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(12, short ? 6 : 10, 12, short ? 6 : 12),
                  child: next != null
                      ? BigButton(
                          text: t(next.$3, next.$4),
                          picture: next.$2.contains('/') ? next.$2 : 'r/ui-play',
                          height: short ? 54 : 74,
                          onTap: () => _open(next.$1),
                        )
                      : _time < 4
                      ? Pulse(
                          child: BigButton(
                            text: t(_times[_time + 1].$1, _times[_time + 1].$2),
                            picture: _times[_time + 1].$3,
                            height: short ? 54 : 74,
                            onTap: () => _open('time:${_time + 1}'),
                          ),
                        )
                      : BigButton(text: t('الحمد لله', 'Alhamdulillah'), picture: 'r/ui-check', height: short ? 54 : 74, onTap: () => Navigator.pop(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static int _cols(int n) => n <= 6 ? 6 : (n + 1) ~/ 2;

  Widget _step(App app, int i, DayStep x, bool next) {
    final done = _room.did(x.$1), name = app.t(x.$3, x.$4);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Press(
        key: ValueKey(x.$1),
        label: name,
        onTap: () => _open(x.$1),
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? doneFill : paper,
                    border: Border.all(color: next ? const Color(0xFFFFC952) : (done ? good : const Color(0xFFB9B6E6)), width: next ? 4 : 2),
                  ),
                  child: !x.$2.contains('/') ? Center(child: Piece(x.$2)) : Image.asset(img(x.$2), fit: BoxFit.contain),
                ),
              ),
              if (done) PositionedDirectional(bottom: -3, end: -3, child: Image.asset(img('r/ui-check'), width: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scene(App app, DayStep? next) {
    final t = app.t, boy = _room.boy, bed = (_time == 0 && !_room.did('bwake')) || (_time == 4 && _room.did('sleep'));
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: LayoutBuilder(
        builder: (_, c) => Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              child: Image.asset(
                img(
                  bed
                      ? boy
                            ? 'r/br-bed'
                            : 'r/dy-bed'
                      : roomPicture(_time, boy),
                ),
                fit: BoxFit.cover,
                alignment: bed ? const Alignment(0, -.5) : Alignment.center,
                gaplessPlayback: true,
              ),
            ),
            if (!bed)
              Positioned.fill(
                child: RoomDecor(_room.decor, set: _room.decorSetId, boy: boy, night: _time == 4),
              ),
            if (!bed)
              Positioned(
                bottom: c.maxHeight * .01,
                height: c.maxHeight * .86,
                child: Semantics(
                  button: true,
                  label: boy ? t('البطل', 'The boy') : t('البنت', 'The girl'),
                  child: GestureDetector(
                    onTap: () {
                      app.sound.fx(Fx.chirp);
                      final l = _love[_touch++ % _love.length];
                      setState(() {
                        _hop = true;
                        _says = t(l.$1, l.$2);
                      });
                      Future<void>.delayed(const Duration(milliseconds: 900), () {
                        if (mounted) setState(() => _hop = false);
                      });
                    },
                    child: AnimatedScale(
                      scale: _hop ? 1.04 : 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.elasticOut,
                      child: Doll(
                        _room.on,
                        boy: boy,
                        face: !_hop
                            ? ''
                            : boy
                            ? 'open'
                            : 'joy',
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 8,
              left: 14,
              right: 14,
              child: Bubble(
                _says ??
                    (next == null
                        ? t('ما شاء الله، أنهيت كل الخطوات!', 'Masha Allah, every step is done!')
                        : t('الخطوة التالية: ${next.$3}', 'Next: ${next.$4}')),
              ),
            ),
            PositionedDirectional(
              end: 8,
              bottom: 8,
              child: RoundPic(picture: 'r/hb-clothes', size: 60, label: t('ملابسي', 'My clothes'), onTap: () => _open(boy ? 'bdress9' : 'gwear$_time')),
            ),
            if (!bed)
              PositionedDirectional(
                start: 8,
                bottom: 8,
                child: RoundPic(picture: 'r/dy-lantern', size: 60, label: t('زينتي', 'My room'), onTap: () => _open('deco')),
              ),
            if (!boy && !bed)
              Positioned.fill(
                child: PhotoCorner(() {
                  _room.photo(_time);
                  setState(() => _says = t('صورة جميلة! هي في الألبوم', 'Lovely photo! It is in the album'));
                }, bottom: 76),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- waking up, washing

class WakeScreen extends StatefulWidget {
  const WakeScreen({super.key});
  @override
  State<WakeScreen> createState() => _WakeState();
}

/// The sun goes to the window, and the child wakes up with alhamdulillah.
class _WakeState extends PlayState<WakeScreen> {
  @override
  String get id => 'bwake';
  @override
  bool get again => false;
  @override
  int get time => 0;
  @override
  String? get line => step == 0 ? 'wake' : 'meal3';
  @override
  String get title => t('أستيقظ', 'Wake up');
  @override
  String get says => step == 0
      ? t('طلع الصبح! نسحب الشمس إلى النافذة', 'Morning is here! Drag the sun to the window')
      : t('الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور', 'All praise is for Allah who gave us life after sleep');
  @override
  String get praise => g(
    'استيقظت نشيطة وحمدت الله',
    'استيقظ البطل نشيطا وحمد الله',
    'She woke up full of energy and thanked Allah',
    'He woke up full of energy and thanked Allah',
  );
  @override
  Widget? get background => step > 0 && !boy ? null : ColoredBox(color: boy ? const Color(0xFF4E7FA0) : const Color(0xFF3B3357));
  Rect _bed(Size z) => cover(z, ratio: boy ? .75 : .8, x: boy ? 1 : .8, y: 0);
  Rect _window(Size z) {
    final b = _bed(z);
    return Rect.fromLTRB(
      b.left + b.width * .74,
      max(b.top + b.height * .01, 0),
      min(b.left + b.width * .99, z.width - 6),
      b.top + b.height * (boy ? .28 : .34),
    );
  }

  @override
  Offset aim(String thing, Size z) => _window(z).center;
  @override
  double landing(String thing) => .9;
  @override
  List<Widget> stage(Size z) => [
    if (boy) coverPicture(step == 0 ? 'r/br-bed' : 'r/br-bed-up', _bed(z)),
    if (!boy && step == 0) coverPicture('r/dy-bed', _bed(z)),
    // up, and glad, in her pyjamas
    if (!boy && step > 0) whole(z, on: {'y': ?room.on['y']}, face: 'joy', height: over ? .66 : .84, lift: over ? .3 : .01),
    if (step == 0)
      Positioned.fromRect(
        rect: _window(z),
        child: const Pulse(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              border: Border.fromBorderSide(BorderSide(color: Color(0xFFFFD35A), width: 5)),
              boxShadow: [BoxShadow(color: Color(0x66FFE27A), blurRadius: 18)],
            ),
          ),
        ),
      ),
  ];
  @override
  List<Thing> get things => [Thing('sun', picture: 'r/gd-sun', label: t('الشمس', 'The sun'), next: true)];
  @override
  Widget? get tray => step == 0
      ? null
      : one(t('الحمد لله', 'Alhamdulillah'), () {
          room.wakeUp();
          win();
        }, picture: 'r/hb-dua');
  @override
  void use(String thing, Offset at) {
    cheer(_window(sceneSize).center, Fx.chirp);
    next();
  }
}

class FaceScreen extends StatefulWidget {
  const FaceScreen({super.key});
  @override
  State<FaceScreen> createState() => _FaceState();
}

/// Water, soap, water, towel and comb.
class _FaceState extends PlayState<FaceScreen> {
  static const _tools = [
    ('w', 'r/br-tap', 'الماء', 'Water'),
    ('s', 'r/dy-soap', 'الصابون', 'Soap'),
    ('t', 'r/dy-towel', 'المنشفة', 'Towel'),
    ('c', 'r/br-comb', 'المشط', 'Comb'),
  ];
  final _foam = <Offset>[];
  bool _wet = false;
  @override
  String get id => 'bwash';
  @override
  String? get line => const ['أغسل وجهي', 'soap', 'أغسل وجهي', 'dry', 'comb'][step];
  @override
  String get title => t('أغسل وجهي', 'I wash my face');
  @override
  void init() {
    _foam.clear();
    _wet = false;
  }

  @override
  String get says => over
      ? t('وجهي نظيف وشعري مرتب!', 'My face is clean and my hair is tidy!')
      : switch (step) {
          0 => t('نفتح الصنبور ونبلل الوجه بالماء', 'Open the tap and wet the face'),
          1 => t('نحرك الصابون على الوجه', 'Move the soap over the face'),
          2 => t('نغسل الصابون بالماء', 'Rinse the soap with water'),
          3 => t('نجفف الوجه بالمنشفة', 'Dry the face with the towel'),
          _ => t('نمشط الشعر برفق', 'Comb the hair gently'),
        };
  @override
  String get praise => g('غسلت وجهها ومشطت شعرها. النظافة جميلة', 'غسل وجهه ومشط شعره. النظافة جميلة', 'A clean face and tidy hair');
  @override
  Widget get background => Image.asset(img('r/br-bath'), fit: BoxFit.cover);
  Offset get _face => mouth - const Offset(0, .045);
  @override
  Offset aim(String thing, Size z) => Offset(_face.dx * z.width, _face.dy * z.height);
  @override
  double landing(String thing) => .9;
  @override
  Fx get rubFx => switch (step) {
    1 => Fx.soap,
    4 => Fx.brush,
    _ => Fx.splash,
  };
  @override
  Rub? get rub => switch (step) {
    1 => Rub('r/dy-soap', _face, .3, 3.2),
    3 => Rub('r/dy-towel', _face, .32, 3.2),
    4 => Rub('r/br-comb', mouth - const Offset(0, .32), .36, 3.6),
    _ => null,
  };
  @override
  void rubbing(double part) {
    final at = toolAt, z = sceneSize, f = aim('', z);
    if (at == null) return;
    // the soap keeps away from his eyes
    if (step == 1 && (at - f).distance < z.width * .22 && at.dy > z.height * (mouth.dy - .07) && _foam.length < 46 && r.nextInt(2) == 0) {
      setState(() => _foam.add(Offset((at.dx + r.nextDouble() * 40 - 20) / z.width, (at.dy + r.nextDouble() * 30 - 15) / z.height)));
    }
    if (step == 4 && r.nextInt(8) == 0) bits(at, Bit.star, 3);
    if (step == 3) _wet = part < .7;
  }

  @override
  void rubDone() {
    cheer(aim('', sceneSize));
    if (step == 4) return later(300, win);
    later(300, next);
  }

  @override
  void use(String thing, Offset at) {
    final z = sceneSize, f = aim('', z);
    app.sound.fx(Fx.water);
    bits(f - const Offset(0, 40), Bit.drop, 26, spread: 60);
    bits(f, Bit.bubble, 10);
    setState(() {
      _foam.clear();
      _wet = true;
    });
    later(700, next);
  }

  static const _drops = [Offset(-.11, -.05), Offset(.1, -.07), Offset(-.06, .05), Offset(.12, .03), Offset(.02, -.1), Offset(-.13, .02)];
  @override
  List<Widget> stage(Size z) => [
    // the hair is seen: no hijab in the bathroom
    big(z, on: boy ? {...room.on, 'h': '1'} : ({...indoors}..removeWhere((k, _) => 'hpw'.contains(k))), face: over ? 'joy' : ''),
    if (_wet && !over)
      for (final d in _drops)
        Positioned(
          left: (_face.dx + d.dx) * z.width,
          top: (_face.dy + d.dy) * z.height,
          width: z.width * .018,
          height: z.width * .03,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xCC9BDCFA),
              borderRadius: BorderRadius.all(Radius.elliptical(10, 16)),
              border: Border.fromBorderSide(BorderSide(color: Color(0xAAFFFFFF))),
            ),
          ),
        ),
    if (!over)
      for (final f in _foam) foam(z, f),
  ];
  @override
  List<Thing> get things => [for (final x in _tools) Thing(x.$1, picture: x.$2, label: t(x.$3, x.$4), off: x.$1 != 'w' || flying('w'), next: x.$1 == 'w')];
}

// ---------------------------------------------------------------- getting dressed

class DressScreen extends StatefulWidget {
  const DressScreen(this.time, {super.key});

  /// 0, 1, 2 or 4: clothes that suit that time. 9: he wears what the child likes.
  final int time;
  @override
  State<DressScreen> createState() => _DressState();
}

class _DressState extends PlayState<DressScreen> {
  /// What suits the time, for top, trousers and shoes, then what does not.
  static const _suits = {
    0: (['3', '5'], ['3', '5'], ['3', '5']),
    1: (['5', '4'], ['5', '4'], ['1', '5']),
    2: (['4'], ['4'], ['4']),
    4: (['1'], ['1'], ['1']),
  };
  static const _others = {
    0: (['1'], ['1'], ['7']),
    1: (['6'], ['7'], ['6']),
    2: (['2', '7'], ['8', '6'], ['2', '8']),
    4: (['6', '7'], ['3', '6'], ['3', '8']),
  };
  static const _tabs = [('t', '5', 'قمصان', 'Tops'), ('b', '5', 'بناطيل', 'Trousers'), ('s', '5', 'أحذية', 'Shoes'), ('h', '2', 'الرأس', 'Head')];
  String _tab = 't';
  late List<List<String>> _choice;
  bool get _free => widget.time == 9;
  @override
  String get id => 'bdress${widget.time}';
  @override
  int get time => _free ? 2 : widget.time;
  @override
  String? get line => step == 0 ? 'dress' : null;
  @override
  String get title => t('ملابسي', 'My clothes');
  static List<String> _of((List<String>, List<String>, List<String>) x, int i) => i == 0
      ? x.$1
      : i == 1
      ? x.$2
      : x.$3;
  @override
  void init() {
    _tab = 't';
    _choice = _free
        ? const []
        : [
            for (var i = 0; i < 3; i++) [..._of(_suits[widget.time]!, i), ..._of(_others[widget.time]!, i)]..shuffle(r),
          ];
  }

  @override
  String get says => over
      ? t('أنا جاهز! شكرا لك', 'I am ready, thank you!')
      : switch (widget.time) {
          0 => t('ملابس المدرسة: اسحب القطعة إلى البطل', 'School clothes: drag each piece to him'),
          1 => t('رجع من المدرسة. ماذا يلبس في البيت؟', 'Back from school. What does he wear at home?'),
          2 => t('وقت اللعب! ماذا يلبس للملعب؟', 'Play time! What does he wear to the pitch?'),
          4 => t('اقترب وقت النوم. ماذا يلبس؟', 'Bedtime is near. What does he wear?'),
          _ => t('اختر ما تحب واسحبه إلى البطل', 'Pick what you like and drag it to him'),
        };
  @override
  String get praise => t('لبس ملابسه وحده وصار جاهزا', 'He got dressed all by himself');
  static const _high = .84;
  @override
  Offset aim(String thing, Size z) => Offset(z.width * .5, z.height * (.99 - _high * (1 - const {'t': .46, 'b': .74, 's': .92, 'h': .18}[thing[1]]!)));
  @override
  double landing(String thing) => 1.5;
  @override
  String? get hinted => _free ? null : 'B${'tbs'[step]}${_of(_suits[widget.time]!, step).first}';
  @override
  List<Widget> stage(Size z) => [whole(z, height: over ? .66 : _high, lift: over ? .3 : .01, face: over ? 'joy' : '')];
  @override
  double trayHeight(bool short) => _free ? (short ? 186 : 250) : super.trayHeight(short);
  @override
  List<Thing> get things {
    if (!_free) {
      return [for (final n in _choice[step].map((n) => 'B${'tbs'[step]}$n')) Thing(n, piece: n, label: pieceName(n, app.store.isAr))];
    }
    final on = room.on;
    return [
      for (final n in boyClothes[_tab]!.keys)
        // the thobe is worn without trousers over it
        if (!(_tab == 'b' && on['t'] == '2'))
          Thing(
            'B$_tab$n',
            piece: _tab == 'h' && n == 1 ? null : 'B$_tab$n',
            picture: _tab == 'h' && n == 1 ? 'r/br-comb' : null,
            next: (on[_tab] ?? '1') == '$n',
          ),
    ];
  }

  @override
  Widget? get tray => !_free
      ? null
      : Column(
          children: [
            SizedBox(
              height: isShort(context) ? 46 : 60,
              child: Row(
                children: [
                  for (final x in _tabs)
                    Expanded(
                      child: Press(
                        label: t(x.$3, x.$4),
                        onTap: () => setState(() => _tab = x.$1),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: x.$1 == _tab ? app.world.acc : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Row(
                            children: [
                              Expanded(child: Piece('B${x.$1}${x.$2}')),
                              Expanded(
                                flex: 2,
                                child: FitText(t(x.$3, x.$4), lines: 1, max: 15, min: 7, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: trayOf(things)),
          ],
        );

  @override
  void use(String thing, Offset at) {
    final k = thing[1], n = thing.substring(2);
    if (!_free && !_of(_suits[widget.time]!, step).contains(n)) {
      return refuse(thing, t('${pieceName(thing, true)} لوقت آخر. جرب غيره', 'That is for another time. Try another one'));
    }
    room.wear(thing);
    if (!_free) room.wear('Bh1');
    // with a top come trousers, when he had none
    if (_free && k == 't' && n != '2' && room.on['b'] == null) room.wear(boyClothes['b']!.containsKey(int.parse(n)) ? 'Bb$n' : 'Bb5');
    cheer(aim(thing, sceneSize));
    if (_free) return setState(() {});
    step < 2 ? next() : win();
  }
}

// ---------------------------------------------------------------- the bag and the way to school

class BagScreen extends StatefulWidget {
  const BagScreen({super.key});
  @override
  State<BagScreen> createState() => _BagState();
}

class _BagState extends PlayState<BagScreen> {
  static const _all = [
    ('r/hb-homework', 'الدفتر', 'Notebook', true),
    ('r/ty-car', 'السيارة', 'Toy car', false),
    ('r/hb-story', 'الكتاب', 'Book', true),
    ('r/dy-sandwich', 'الشطيرة', 'Sandwich', true),
    ('r/hb-ball', 'الكرة', 'Ball', false),
    ('r/dy-water', 'الماء', 'Water', true),
    ('r/ty-dino', 'الديناصور', 'Dinosaur', false),
    ('g/apple', 'التفاحة', 'Apple', true),
  ];
  final _in = <int>[];
  @override
  String get id => 'bbag';
  @override
  int get time => 0;
  @override
  String? get line => 'bag';
  @override
  String get title => t('أجهز حقيبتي', 'I pack my bag');
  @override
  void init() => _in.clear();
  @override
  String get says =>
      over ? t('حقيبتي جاهزة!', 'My bag is ready!') : t('ماذا نأخذ إلى المدرسة؟ نسحبه إلى الحقيبة', 'What do we take to school? Drag it into the bag');
  @override
  String get praise => g('جهزت حقيبتها بنفسها ولم تنس شيئا', 'جهز حقيبته بنفسه ولم ينس شيئا', 'The bag is packed and nothing is forgotten');
  @override
  Widget get corner => counter(_in.length, 5);
  double _size(Size z) => min(z.width * .74, z.height * .68);
  @override
  Offset aim(String thing, Size z) => Offset(z.width * .5, z.height * .97 - _size(z) * .62);
  @override
  double landing(String thing) => .4;
  @override
  String? get hinted => [
    for (final (i, x) in _all.indexed)
      if (x.$4 && !_in.contains(i)) '$i',
  ].firstOrNull;
  @override
  double trayHeight(bool short) => short ? 168 : 232;
  @override
  List<Widget> stage(Size z) {
    final s = _size(z);
    if (over) {
      final b = z.height * .24;
      return [
        whole(z, height: .66, lift: .3, x: .6, face: 'joy'),
        Positioned(
          left: z.width * .08,
          bottom: z.height * .33,
          width: b,
          height: b,
          child: Image.asset(img('r/hb-bag'), fit: BoxFit.contain),
        ),
      ];
    }
    return [
      Positioned(
        left: (z.width - s) / 2,
        top: z.height * .97 - s,
        width: s,
        height: s,
        child: AnimatedScale(
          scale: near ? 1.06 : 1,
          duration: const Duration(milliseconds: 200),
          child: TweenAnimationBuilder<double>(
            key: ValueKey(_in.length),
            tween: Tween(begin: _in.isEmpty ? 1 : 1.12, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut,
            builder: (_, v, c) => Transform.scale(scale: v, child: c),
            child: Image.asset(img('r/hb-bag'), fit: BoxFit.contain),
          ),
        ),
      ),
    ];
  }

  @override
  List<Thing> get things => [for (final (i, x) in _all.indexed) Thing('$i', picture: x.$1, label: t(x.$2, x.$3), gone: _in.contains(i))];
  @override
  void use(String thing, Offset at) {
    final i = int.parse(thing);
    if (!_all[i].$4) return refuse(thing, t('اللعبة تنتظرك في البيت', 'The toy waits for you at home'));
    cheer(aim(thing, sceneSize));
    setState(() => _in.add(i));
    if (_in.length == 5) return later(600, win);
    talk(t('أحسنت! ماذا أيضا؟', 'Well done! What else?'));
  }
}

class SchoolScreen extends StatefulWidget {
  const SchoolScreen({super.key});
  @override
  State<SchoolScreen> createState() => _SchoolState();
}

/// The dua of leaving home, then he is pulled along the path to the school.
class _SchoolState extends PlayState<SchoolScreen> {
  /// She goes in what she chose, or in her uniform, with her bag.
  Outfit get _uniform {
    final o = room.on, own = dressed(o) && !'pwy'.split('').any(o.containsKey);
    return {
      ...own ? o : const {'u': '1', 'h': '1', 's': '3'},
      'g': '1',
    };
  }

  /// How far, then x, y of his feet and his height, all in parts of a hundred of the picture.
  static const _path = [(0.0, 52.0, 97.0, 58.0), (.35, 56.0, 80.0, 36.0), (.65, 51.0, 64.0, 21.0), (.85, 42.0, 54.0, 14.0), (1.0, 32.0, 48.0, 10.0)];
  static const _stars = [.22, .42, .6, .78];
  double _p = 0;
  int _steps = 0;
  bool _there = false;
  @override
  String get id => 'bschool';
  @override
  String? get line => step == 0 ? 'dua' : 'school';
  @override
  String get title => t('إلى المدرسة', 'To school');
  @override
  void init() {
    _p = 0;
    _steps = 0;
    _there = false;
  }

  @override
  String get says => over
      ? t('وصلت في الموعد!', 'I arrived on time!')
      : step == 0
      ? t('ماذا نقول عندما نخرج من البيت؟', 'What do we say when we leave home?')
      : g('اسحبي البنت على الطريق إلى المدرسة', 'اسحب البطل على الطريق إلى المدرسة', 'Drag her along the path to school', 'Drag him along the path to school');
  @override
  String get praise => g('خرجت مبكرة ووصلت إلى المدرسة في الموعد', 'خرج مبكرا ووصل إلى المدرسة في الموعد', 'Early out, and at school on time');
  @override
  Widget get background => const ColoredBox(color: Color(0xFF9BD27A));

  static (double, double, double) _at(double p) {
    var i = 0;
    while (i < _path.length - 2 && p > _path[i + 1].$1) {
      i++;
    }
    final a = _path[i], b = _path[i + 1], k = (p - a.$1) / (b.$1 - a.$1);
    return (a.$2 + (b.$2 - a.$2) * k, a.$3 + (b.$3 - a.$3) * k, a.$4 + (b.$4 - a.$4) * k);
  }

  Offset _feet(double p, Size z) {
    final s = cover(z);
    final (x, y, _) = _at(p);
    return s.topLeft + Offset(x * s.width, y * s.height) / 100;
  }

  @override
  (Offset, Offset)? handOver(Size z) => step == 0 ? null : (_feet(_p, z) - Offset(0, cover(z).height * _at(_p).$3 / 200), _feet(min(1, _p + .5), z));
  @override
  Duration get handAfter => const Duration(milliseconds: 900);

  void _pull(Offset p, Size z) {
    if (_there) return;
    final s = cover(z), y = (p.dy - s.top) / s.height * 100 + 6, to = ((97 - y) / (97 - 48)).clamp(0.0, 1.0);
    if (to <= _p) return;
    final before = _p;
    setState(() => _p = min(to, _p + .03));
    for (final x in _stars) {
      if (before < x && _p >= x) cheer(_feet(x, z) - Offset(0, s.height * _at(x).$3 / 200));
    }
    if ((_p * 16).floor() > (before * 16).floor()) {
      app.sound.fx(Fx.tap);
      setState(() => _steps++);
    }
    if (_p < 1) return;
    _there = true;
    later(500, win);
  }

  @override
  List<Widget> stage(Size z) {
    final s = cover(z), at = over ? .5 : _p, h = s.height * _at(at).$3 / 100, feet = _feet(at, z);
    return [
      coverPicture('r/br-street', s),
      if (!over)
        for (final x in _stars)
          if (_p < x)
            () {
              // beside him, once on the left and once on the right, so that he never hides one
              final side = (_stars.indexOf(x).isEven ? -1 : 1) * s.width * _at(x).$3 * .0042,
                  q = _feet(x, z) + Offset(side, 0),
                  k = s.width * (4 + _at(x).$3 * .16) / 100;
              return Positioned(
                left: q.dx - k / 2,
                top: q.dy - s.height * _at(x).$3 * .0035 - k / 2,
                width: k,
                height: k,
                child: Pulse(child: Image.asset(img('r/ui-star'), fit: BoxFit.contain)),
              );
            }(),
      Positioned(
        left: feet.dx - h / 3,
        top: feet.dy - h,
        width: h * 2 / 3,
        height: h,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _steps.isEven ? .03 : -.03),
          duration: const Duration(milliseconds: 180),
          builder: (_, v, c) => Transform.rotate(angle: v, alignment: Alignment.bottomCenter, child: c),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: Doll(boy ? outdoors('3') : _uniform, boy: boy)),
              // the bag in his hand; hers is on her back
              if (boy)
                Positioned(
                  left: h * .39,
                  top: h * .62,
                  width: h * .22,
                  height: h * .22,
                  child: Image.asset(img('r/hb-bag'), fit: BoxFit.contain),
                ),
            ],
          ),
        ),
      ),
      if (step == 1 && !over)
        // the key keeps the finger's hold while stars go away
        Positioned.fill(
          key: const ValueKey('finger'),
          child: Semantics(
            label: t('الطريق', 'The path'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => _pull(d.localPosition, z),
              onPanUpdate: (d) => _pull(d.localPosition, z),
              // a touch takes him to the next star
              onTap: () {
                for (var i = 1; i < 9; i++) {
                  later(i * 60, () => _pull(_feet(min(1, _p + .03), z) - Offset(0, s.height * .061), z));
                }
              },
            ),
          ),
        ),
    ];
  }

  @override
  Widget? get tray => step == 0 ? one(t('بسم الله، توكلت على الله', 'Bismillah, tawakkaltu ala Allah'), next, picture: 'r/hb-dua') : progress(_p);
  @override
  double trayHeight(bool short) => step == 0 ? super.trayHeight(short) : (short ? 48 : 60);
}

// ---------------------------------------------------------------- football

class BallScreen extends StatefulWidget {
  const BallScreen({super.key});
  @override
  State<BallScreen> createState() => _BallState();
}

/// The ball is flicked into the goal, five times. The star in the goal moves to and fro.
class _BallState extends PlayState<BallScreen> with SingleTickerProviderStateMixin {
  static const _need = 5, _spot = Offset(.5, .84);
  late final _star = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))..repeat(reverse: true);
  int _goals = 0;
  Offset? _from, _ball;
  bool _fly = false, _joy = false;
  Offset _moved = Offset.zero;
  @override
  String get id => 'bball';
  @override
  String? get line => 'ball';
  @override
  String get title => t('كرة القدم', 'Football');
  @override
  void init() {
    _goals = 0;
    _fly = _joy = false;
    _ball = _from = null;
  }

  @override
  void dispose() {
    _star.dispose();
    super.dispose();
  }

  @override
  String get says => over ? t('خمسة أهداف! لعبة رائعة', 'Five goals! What a game') : t('ادفع الكرة بإصبعك إلى المرمى', 'Flick the ball into the goal');
  @override
  String get praise => t('لعب بنشاط ولم يغضب من أحد. الرياضة قوة', 'He played well and was kind to everyone');
  @override
  Widget get corner => counter(_goals, _need);
  @override
  Widget get background => const ColoredBox(color: Color(0xFF6DB33F));
  @override
  double trayHeight(bool short) => short ? 52 : 70;
  @override
  Widget get tray => Row(
    children: [
      for (var i = 0; i < _need; i++)
        Expanded(
          child: Opacity(
            opacity: i < _goals ? 1 : .3,
            child: Image.asset(img('r/hb-ball'), fit: BoxFit.contain),
          ),
        ),
    ],
  );

  Offset _p(Size z, Offset at) => cover(z).topLeft + Offset(at.dx * cover(z).width, at.dy * cover(z).height);
  double get _starX => .38 + .24 * Curves.easeInOut.transform(_star.value);
  @override
  (Offset, Offset)? handOver(Size z) => (_p(z, _spot), _p(z, const Offset(.5, .42)));
  @override
  Duration get handAfter => const Duration(milliseconds: 1200);

  /// [x] is where it reaches the goal, in parts of the picture.
  void _kick(double x) {
    if (_fly || over) return;
    final inside = x > .33 && x < .67, near = (x - _starX).abs() < .09, z = sceneSize;
    app.sound.fx(Fx.knock);
    setState(() {
      _fly = true;
      _ball = Offset(x.clamp(.06, .94), inside ? .405 : .3);
    });
    later(620, () {
      if (inside) {
        cheer(_p(z, _ball!), near ? Fx.clap : Fx.ok);
        setState(() {
          _goals++;
          _joy = true;
        });
        talk(near ? t('هدف رائع، أصبت النجمة!', 'Great goal, right on the star!') : t('هدف!', 'Goal!'));
      } else {
        app.sound.fx(Fx.no);
        talk(t('قريبة! حاول مرة أخرى', 'So close! Try again'));
      }
      later(850, () {
        if (_goals >= _need) return win();
        setState(() {
          _ball = null;
          _fly = _joy = false;
        });
      });
    });
  }

  @override
  List<Widget> stage(Size z) {
    final s = cover(z), at = _p(z, _ball ?? _spot), k = s.width * (_ball == null ? .17 : .06);
    if (over) return [coverPicture('r/br-pitch', s), whole(z, on: outdoors('4'), height: .62, lift: .3)];
    return [
      coverPicture('r/br-pitch', s),
      AnimatedBuilder(
        animation: _star,
        builder: (_, c) {
          final p = _p(z, Offset(_starX, .385));
          return Positioned(left: p.dx - s.width * .045, top: p.dy - s.width * .045, width: s.width * .09, height: s.width * .09, child: c!);
        },
        child: Image.asset(img('r/ui-star'), fit: BoxFit.contain),
      ),
      Positioned(
        // all of him is in the picture, on a narrow phone too
        left: max(_p(z, const Offset(.21, 0)).dx, s.height * .1) - s.height * .46 / 3,
        top: s.top + s.height * .47,
        height: s.height * .46,
        child: AnimatedSlide(
          offset: Offset(0, _joy ? -.06 : 0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          child: Doll(outdoors('4'), boy: true, face: _joy ? 'open' : ''),
        ),
      ),
      AnimatedPositioned(
        // back to its spot at once, to the goal in a flight
        duration: Duration(milliseconds: _fly ? 600 : 0),
        curve: Curves.easeOut,
        left: at.dx - k / 2,
        top: at.dy - k / 2,
        width: k,
        height: k,
        child: AnimatedRotation(
          turns: _fly ? 2.5 : 0,
          duration: Duration(milliseconds: _fly ? 600 : 0),
          child: Image.asset(img('r/hb-ball'), fit: BoxFit.contain),
        ),
      ),
      Positioned.fill(
        key: const ValueKey('finger'),
        child: Semantics(
          button: true,
          label: t('الكرة', 'The ball'),
          onTap: () => _kick(.5),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // a touch sends it towards where the finger points
            onTapUp: (d) => _kick(.5 + ((d.localPosition.dx - s.left) / s.width - .5) * .6),
            onPanStart: (d) {
              _from = d.localPosition;
              _moved = Offset.zero;
            },
            onPanUpdate: (d) => _moved = d.localPosition - (_from ?? d.localPosition),
            onPanEnd: (_) {
              if (_from == null || _moved.dy > -10) return;
              _kick(.5 + _moved.dx * (s.height * .43 / -_moved.dy) / s.width * .8);
              _from = null;
            },
          ),
        ),
      ),
    ];
  }
}
