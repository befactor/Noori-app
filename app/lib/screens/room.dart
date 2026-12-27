import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/clothes.dart';
import '../core/room.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/doll.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'room_boy.dart';
import 'room_play.dart';

/// Arabic, English, picture, what she says, and when she is ready.
typedef _Time = (String, String, String, String, String);
const _times = <_Time>[
  ('الصباح', 'Morning', 'r/pr-0', 'صباح الخير! ألبسيني للمدرسة', 'Good morning! Dress me for school'),
  ('الظهر', 'Noon', 'r/pr-1', 'حان وقت صلاة الظهر، هيا نصلي', 'It is time for Dhuhr, let\'s pray'),
  ('العصر', 'Afternoon', 'r/pr-2', 'وقت اللعب! اختاري نشاطا', 'Play time! Pick an activity'),
  ('المغرب', 'Evening', 'r/pr-3', 'سنزور جدتي، اختاري أجمل ثيابي', 'We are visiting grandma, choose my best'),
  ('الليل', 'Night', 'r/pr-4', 'اقترب وقت النوم، أين بيجامتي؟', 'Bedtime is near, where are my pyjamas?'),
];

int roomTimeAt(int hour) => hour < 4
    ? 4
    : hour < 11
    ? 0
    : hour < 15
    ? 1
    : hour < 17
    ? 2
    : hour < 20
    ? 3
    : 4;

String roomPicture(int time, bool boy) => 'r/${boy ? 'br' : 'gr'}-room-${const ['am', 'pm', 'pm', 'pm', 'nt'][time]}';

/// "My room": the girl is dressed, fed and led to prayer, and there is a new activity every day.
/// The boys have [BoyRoomScreen].
class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key, this.time});
  final int? time;
  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  late final App _app = App.read(context);
  late final Room _room = Room(_app.store);
  late int _time = widget.time ?? roomTimeAt(_app.store.hour);
  late String _tab = _time == 4 ? 'y' : 'q';
  bool _joy = false, _flash = false;
  String? _says;
  int _touch = 0;

  /// key, Arabic, English, the piece on the tab, the kinds behind it; 'q' are the ready sets.
  static const _tabs = [
    ('q', 'أطقم', 'Sets', '', ''),
    ('d', 'فساتين', 'Dresses', 'd1', 'dupw'),
    ('b', 'بلايز', 'Tops', 'b2', 'ba'),
    ('k', 'تنانير', 'Skirts', 'k4', 'k'),
    ('h', 'الرأس', 'Head', 'h3', 'hr'),
    ('s', 'أحذية', 'Shoes', 's3', 'sg'),
    ('o', 'معاطف', 'Coats', 'o1', 'oft'),
    ('j', 'زينة', 'Jewellery', 'n1', 'ncel'),
  ];
  static const _night = [('y', 'بيجاما', 'Pyjamas', 'y1', 'y'), ('h', 'الرأس', 'Head', 'h3', 'hr'), ('s', 'أحذية', 'Shoes', 's3', 's')];

  static const _love = [
    ('أحبك!', 'I love you!'),
    ('هيا نلعب معا!', 'Let\'s play together!'),
    ('شكرا لأنك تعتنين بي', 'Thank you for looking after me'),
    ('ما أجمل هذا اليوم!', 'What a lovely day!'),
    ('أنت صديقتي المفضلة', 'You are my best friend'),
  ];

  void _smile([String? says]) {
    setState(() {
      _joy = true;
      if (says != null) _says = says;
    });
    Future<void>.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _joy = false);
    });
  }

  void _wearSet(int i) {
    final put = _room.toggleSet(i), t = _app.t;
    _app.sound.fx(put ? Fx.ok : Fx.tap);
    if (!put) return setState(() => _says = t(_times[_time].$4, _times[_time].$5));
    _smile(t(roomSets[i].$2, roomSets[i].$3));
    if (++_touch % 5 == 0) _app.teacher.praise();
  }

  /// Pulled onto her: it is put on, never taken off.
  void _drop(String id) {
    if (id[0] == 'q') {
      if (!_room.wearsSet(int.parse(id.substring(1)))) _wearSet(int.parse(id.substring(1)));
    } else if (_room.on[id[0]] != id.substring(1)) {
      _wear(id);
    }
  }

  void _wear(String id) {
    final put = _room.toggle(id), t = _app.t;
    _app.sound.fx(put ? Fx.ok : Fx.tap);
    if (put) {
      _smile(pieceName(id, _app.store.isAr));
      if (++_touch % 5 == 0) _app.teacher.praise();
    } else {
      setState(() => _says = t(_times[_time].$4, _times[_time].$5));
    }
  }

  Future<void> _play(Widget w) async {
    await Navigator.push(context, rise<void>(w));
    if (mounted) setState(() => _says = null);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context);
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(
                  title: t('غرفتي', 'My room'),
                  end: RoundPic(picture: 'r/dy-frame', size: short ? 48 : 56, label: t('ألبوم الصور', 'Photo album'), onTap: () => _play(const AlbumScreen())),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      for (final (i, x) in _times.indexed)
                        Expanded(
                          child: Press(
                            label: t(x.$1, x.$2),
                            onTap: () => setState(() {
                              _time = i;
                              _says = null;
                              _tab = i == 4 ? 'y' : 'q';
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: short ? 40 : 58,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: i == _time ? app.world.acc : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: short
                                  ? Image.asset(img(x.$3), fit: BoxFit.contain)
                                  : Column(
                                      children: [
                                        Expanded(child: Image.asset(img(x.$3), fit: BoxFit.contain)),
                                        SizedBox(
                                          height: 18,
                                          child: FitText(t(x.$1, x.$2), lines: 1, max: 13, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  flex: 11,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: _scene(app)),
                ),
                Expanded(flex: short ? 8 : 7, child: _wardrobe(app)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scene(App app) {
    final t = app.t, on = _room.on, x = _times[_time];
    final p = roomPrayers[_time], play = _room.todayPlay;
    final side = <(String, String, bool, Widget)>[
      ('r/rt-pray', t(p.$1, p.$2), _room.did('pray$_time'), PrayTogether(_time)),
      if (_time < 4) (roomMeals[_time].$5, t(roomMeals[_time].$1, roomMeals[_time].$2), _room.did('meal$_time'), MealScreen(_time)),
      if (_time == 0 || _time == 4) ('r/hb-teeth', t('الأسنان', 'Teeth'), _room.did('teeth$_time'), TeethScreen(_time)),
      if (_time < 4) (play.$4, t('نشاطي', 'Play'), _room.did(play.$1), const PlaysScreen()),
      if (_time == 4) ('r/dy-basket', t('الخزانة', 'Tidy'), _room.did('closet'), const TidyScreen()),
      if (_time == 4) ('r/hb-sleep', t('النوم', 'Sleep'), _room.did('sleep'), const SleepScreen()),
    ];
    final next = side.where((a) => !a.$3).firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: LayoutBuilder(
        builder: (_, c) {
          final h = c.maxHeight, w = c.maxWidth, dh = h * (isShort(context) ? .84 : .9), b = ((h - 20) / 4 - 8).clamp(40.0, 74.0);
          return Stack(
            children: [
              Positioned.fill(child: Image.asset(img(roomPicture(_time, false)), fit: BoxFit.cover, gaplessPlayback: true)),
              for (final d in _room.decor)
                Positioned(
                  left: w * d.$2 / 100 - w * .09,
                  top: h * d.$3 / 100 - w * .18,
                  width: w * .18,
                  height: w * .18,
                  child: Image.asset(img('r/dy-${d.$1}'), fit: BoxFit.contain),
                ),
              Positioned(
                bottom: h * .01,
                left: w / 2 - dh / 3 + 14,
                height: dh,
                child: DragTarget<String>(
                  onAcceptWithDetails: (d) => _drop(d.data),
                  builder: (_, _, _) => Semantics(
                    button: true,
                    label: t('البنت', 'The girl'),
                    child: GestureDetector(
                      onTap: () {
                        app.sound.fx(Fx.chirp);
                        final l = _love[_touch++ % _love.length];
                        _smile(t(l.$1, l.$2));
                      },
                      child: AnimatedScale(
                        scale: _joy ? 1.03 : 1,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        child: Doll(on, face: _joy ? 'joy' : ''),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(top: 8, left: w * .2, right: 10, child: Bubble(_says ?? t(x.$4, x.$5))),
              Positioned(
                left: 8,
                top: 8,
                child: Column(
                  children: [
                    for (final a in side)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TapHint(
                          key: ValueKey('$_time${a.$1}'),
                          on: a == next,
                          after: const Duration(seconds: 4),
                          child: Press(
                            label: a.$2,
                            onTap: () => _play(a.$4),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: b,
                                  height: b,
                                  padding: const EdgeInsets.fromLTRB(5, 4, 5, 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .95),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: a.$3 ? good : app.world.acc, width: 3),
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(child: Image.asset(img(a.$1), fit: BoxFit.contain)),
                                      SizedBox(
                                        height: b * .26,
                                        child: FitText(a.$2, lines: 1, max: 15, min: 6, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
                                      ),
                                    ],
                                  ),
                                ),
                                if (a.$3) Positioned(right: -6, top: -4, child: Image.asset(img('r/ui-check'), width: 24)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: Press(
                  label: t('صورة للألبوم', 'A photo for the album'),
                  onTap: () {
                    _room.photo(_time);
                    setState(() {
                      _flash = true;
                      _says = t('صورة جميلة! هي في الألبوم', 'Lovely photo! It is in the album');
                    });
                    Future<void>.delayed(const Duration(milliseconds: 120), () {
                      if (mounted) setState(() => _flash = false);
                    });
                  },
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.photo_camera_rounded, color: ink, size: 28),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _flash ? 1 : 0,
                    duration: Duration(milliseconds: _flash ? 40 : 450),
                    child: const ColoredBox(color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _wardrobe(App app) {
    final t = app.t,
        short = isShort(context),
        on = _room.on,
        tabs = _time == 4 ? _night : _tabs,
        tab = tabs.firstWhere((x) => x.$1 == _tab, orElse: () => tabs.first);
    final ids = [
      if (tab.$1 == 'q')
        for (final i in _room.sets) 'q$i',
      for (final k in tab.$5.split('').where((k) => k.isNotEmpty))
        for (var i = 1; i <= clothes[k]!.length; i++)
          if (_room.open('$k$i')) '$k$i',
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
          child: Row(
            children: [
              for (final x in tabs)
                Expanded(
                  child: Press(
                    label: t(x.$2, x.$3),
                    onTap: () => setState(() => _tab = x.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: short ? 42 : 58,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: x == tab ? app.world.acc : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Column(
                        children: [
                          Expanded(child: Center(child: x.$1 == 'q' ? _SetView(roomSets.first.$1) : Piece(x.$4))),
                          if (!short)
                            SizedBox(
                              height: 16,
                              child: FitText(t(x.$2, x.$3), lines: 1, max: 13, min: 6, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Pages(
            key: ValueKey(tab.$1),
            count: ids.length,
            tile: tab.$1 == 'q' ? (short ? const Size(56, 70) : const Size(72, 92)) : (short ? const Size(56, 56) : const Size(64, 64)),
            gap: 6,
            maxCols: tab.$1 == 'q' || ids.length > 6 ? 5 : 4,
            slim: true,
            tall: 1.35,
            item: (_, i) {
              final id = ids[i], set = id[0] == 'q', n = int.parse(id.substring(1)), worn = set ? _room.wearsSet(n) : on[id[0]] == id.substring(1);
              final view = set ? _SetView(roomSets[n].$1) : Piece(id);
              final tile = Press(
                label: set ? t(roomSets[n].$2, roomSets[n].$3) : pieceName(id, app.store.isAr),
                onTap: () => set ? _wearSet(n) : _wear(id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: worn ? const Color(0xFFD9F8EC) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: worn ? good : Colors.white, width: 3),
                    boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: view,
                ),
              );
              // upwards it is pulled onto her; sideways the pages turn
              return Draggable<String>(
                data: id,
                affinity: Axis.vertical,
                onDragStarted: () => app.sound.fx(Fx.tap),
                dragAnchorStrategy: (_, _, _) => const Offset(50, 80),
                feedback: SizedBox(width: 100, height: 100, child: view),
                childWhenDragging: Opacity(opacity: .4, child: tile),
                child: tile,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A ready set on a small girl, from her head to the hem.
class _SetView extends StatelessWidget {
  const _SetView(this.on);
  final Outfit on;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final h = c.maxHeight, w = c.maxWidth, d = min(h * 1.3, w * 2.3);
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: OverflowBox(
          alignment: const Alignment(0, -.82),
          minWidth: 0,
          minHeight: 0,
          maxWidth: d * 2 / 3,
          maxHeight: d,
          child: SizedBox(width: d * 2 / 3, height: d, child: Doll(on, small: true)),
        ),
      );
    },
  );
}

/// What the girl says, over the scene.
class Bubble extends StatelessWidget {
  const Bubble(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: Container(
      constraints: BoxConstraints(maxHeight: isShort(context) ? 48 : 62),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .96),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .15), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: FitText(text, hug: true, lines: 2, max: 20, min: 9, style: (z) => disp(z, w: FontWeight.w600, h: 1.25)),
    ),
  );
}
