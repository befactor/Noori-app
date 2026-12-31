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

/// What she says in her wardrobe at each time of the day.
const _wishes = [
  ('صباح الخير! ألبسيني للمدرسة: زي أو بلوزة وتنورة، وحذاء وحقيبة', 'Good morning! Dress me for school: a uniform or a top and skirt, shoes and a bag'),
  ('رجعت من المدرسة. أريد ثيابا مريحة للبيت', 'Back from school. Something comfortable for home, please'),
  ('وقت اللعب! ماذا ألبس؟', 'Play time! What shall I wear?'),
  ('سنزور جدتي. اختاري أجمل ثيابي وزينة', 'We are visiting grandma. Choose my best clothes and jewellery'),
  ('اقترب وقت النوم. اختاري لي بيجاما', 'Bedtime is near. Choose my pyjamas'),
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

/// The trim is painted outside the scene, so drag coordinates stay unchanged.
class RoomFrame extends StatelessWidget {
  const RoomFrame({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      boxShadow: const [
        BoxShadow(color: Color(0x5534204B), blurRadius: 10, offset: Offset(0, 6)),
        BoxShadow(color: Color(0xFFB56737), spreadRadius: 3, offset: Offset(0, 2)),
        BoxShadow(color: goldLine, spreadRadius: 3),
        BoxShadow(color: Color(0xFFFFF9DF), spreadRadius: 1.5),
      ],
    ),
    child: child,
  );
}

/// Her wardrobe, a page of its own: opened from the step of the day or from the corner of the room.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen(this.time, {super.key});
  final int time;
  @override
  State<WardrobeScreen> createState() => _WardrobeState();
}

class _WardrobeState extends State<WardrobeScreen> {
  late final App _app = App.read(context);
  late final Room _room = Room(_app.store);
  int get _time => widget.time;
  late String _tab = _time == 4 ? 'y' : 'q';
  bool _joy = false;
  String? _says;
  int _touch = 0;

  bool get _ready => suits(_room.on, _time);
  String get _wish => _ready ? _app.t('ما شاء الله، أنت جاهزة!', 'Masha Allah, you are ready!') : _app.t(_wishes[_time].$1, _wishes[_time].$2);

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

  void _smile([String? says]) {
    setState(() {
      _joy = true;
      if (says != null) _says = says;
    });
    Future<void>.delayed(const Duration(milliseconds: 1700), () {
      if (!mounted) return;
      setState(() {
        _joy = false;
        // after the name of the piece, that she is ready
        if (_ready) _says = null;
      });
    });
  }

  void _wearSet(int i) {
    final was = _ready, put = _room.toggleSet(i), t = _app.t;
    _app.sound.fx(
      !put
          ? Fx.tap
          : _ready && !was
          ? Fx.clap
          : Fx.ok,
    );
    if (!put) return setState(() => _says = null);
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
    final was = _ready, put = _room.toggle(id);
    _app.sound.fx(
      !put
          ? Fx.tap
          : _ready && !was
          ? Fx.clap
          : Fx.ok,
    );
    if (put) {
      _smile(pieceName(id, _app.store.isAr));
      if (++_touch % 5 == 0) _app.teacher.praise();
    } else {
      setState(() => _says = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context);
    return PopScope(
      // dressed for the time of the day: the step is done, whichever way she leaves
      onPopInvokedWithResult: (_, _) {
        if (_ready) _room.mark('gwear$_time');
      },
      child: Scaffold(
        body: Sky(
          child: SafeArea(
            child: Column560(
              max: 760,
              child: Column(
                children: [
                  TopBar(
                    title: t('ملابسي', 'My clothes'),
                    end: Image.asset(img('r/hb-clothes'), width: short ? 48 : 56, height: short ? 48 : 56),
                  ),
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
      ),
    );
  }

  Widget _scene(App app) {
    final t = app.t, on = _room.on, short = isShort(context);
    return RoomFrame(
      child: LayoutBuilder(
        builder: (_, c) {
          final h = c.maxHeight, w = c.maxWidth, dh = h * (short ? .84 : .9);
          return Stack(
            children: [
              Positioned.fill(child: Image.asset(img(roomPicture(_time, false)), fit: BoxFit.cover, gaplessPlayback: true)),
              Positioned.fill(
                child: RoomDecor(_room.decor, set: _room.decorSetId, boy: false, night: _time == 4),
              ),
              Positioned(
                bottom: h * .01,
                left: w / 2 - dh / 3,
                height: dh,
                child: DragTarget<String>(
                  onAcceptWithDetails: (d) => _drop(d.data),
                  builder: (_, _, _) => Semantics(
                    label: t('البنت', 'The girl'),
                    child: AnimatedScale(
                      scale: _joy ? 1.03 : 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.elasticOut,
                      child: Doll(on, face: _joy ? 'joy' : ''),
                    ),
                  ),
                ),
              ),
              Positioned(top: 8, left: 14, right: 14, child: Bubble(_says ?? _wish)),
              Positioned.fill(
                child: PhotoCorner(() {
                  _room.photo(_time);
                  setState(() => _says = t('صورة جميلة! هي في الألبوم', 'Lovely photo! It is in the album'));
                }),
              ),
              if (_ready)
                PositionedDirectional(
                  start: 8,
                  bottom: 8,
                  child: TapHint(
                    child: Pulse(
                      child: BigButton(
                        text: t('أنا جاهزة', 'I am ready'),
                        picture: 'r/ui-check',
                        height: short ? 50 : 58,
                        wide: false,
                        onTap: () => Navigator.pop(context),
                      ),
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
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
          child: Row(
            children: [
              for (final x in tabs)
                Expanded(
                  child: Press(
                    label: t(x.$2, x.$3),
                    onTap: () => setState(() => _tab = x.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: short ? 44 : 62,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: x == tab ? sun : const Color(0xFFFFF7E1),
                        boxShadow: [BoxShadow(color: x == tab ? const Color(0xFFC57146) : const Color(0x66301C54), offset: Offset(0, x == tab ? 4 : 2))],
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: x == tab ? const Color(0xFFFFF3A1) : goldLine, width: 2),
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
                    color: worn ? const Color(0xFFCCF7DF) : const Color(0xFFFFFCF0),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: worn ? good : goldLine, width: 3),
                    boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(child: view),
                      if (worn) PositionedDirectional(end: 0, top: 0, child: Image.asset(img('r/ui-check'), width: 18, height: 18)),
                    ],
                  ),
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

/// The camera in the corner of the scene, and its flash.
class PhotoCorner extends StatefulWidget {
  const PhotoCorner(this.onTap, {super.key, this.bottom = 8});
  final VoidCallback onTap;
  final double bottom;
  @override
  State<PhotoCorner> createState() => _PhotoCornerState();
}

class _PhotoCornerState extends State<PhotoCorner> {
  bool _flash = false;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      PositionedDirectional(
        end: 14,
        bottom: widget.bottom,
        child: Press(
          label: App.of(context).t('صورة للألبوم', 'A photo for the album'),
          onTap: () {
            widget.onTap();
            setState(() => _flash = true);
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E8),
        border: Border.all(color: goldLine, width: 2),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .15), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: FitText(text, hug: true, lines: 2, max: 20, min: 9, style: (z) => disp(z, w: FontWeight.w600, h: 1.25)),
    ),
  );
}
