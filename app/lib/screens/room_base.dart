import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/room.dart';
import '../core/sound.dart';
import '../core/teacher.dart';
import '../core/theme.dart';
import '../widgets/doll.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'play.dart' show gameRandom;
import 'room.dart';
import 'room_boy.dart' show stepAfter;
import 'room_play.dart' show GiftBoxScreen;

/// A thing in the tray below the scene: it is dragged onto the scene, or only touched and goes there by itself.
class Thing {
  const Thing(
    this.id, {
    this.picture,
    this.piece,
    this.child,
    this.label = '',
    this.off = false,
    this.gone = false,
    this.next = false,
    this.scale = 1,
    this.count = 0,
  });
  final String id, label;
  final String? picture, piece;
  final Widget? child;

  /// Not yet its turn, or already used.
  final bool off, gone;

  /// The one to take now, or the one chosen.
  final bool next;
  final double scale;

  /// How many are still needed, shown when more than one.
  final int count;
  Widget get view => child ?? (piece != null ? Piece(piece!) : Image.asset(img(picture!), fit: BoxFit.contain));
}

/// Something to rub over a place: brushing, combing, ironing.
class Rub {
  const Rub(this.tool, this.at, this.radius, this.need);
  final String tool;

  /// The place in parts of the scene, its radius in parts of the scene's width, and how much rubbing it takes.
  final Offset at;
  final double radius, need;
}

/// A thing on its way from the tray to its place, or back.
class _Flight {
  _Flight(this.thing, this.from, this.to, this.end);
  final Thing thing;
  final Offset from, to;
  final double end;
}

const _flightMs = 330;

/// What all activities of the room share: a scene, what is said, a tray of things, the hand that shows, and a happy end.
abstract class PlayState<T extends StatefulWidget> extends State<T> {
  late final App app = App.read(context);
  late final Room room = Room(app.store);
  late final bool boy = room.boy;
  final Random r = gameRandom();
  final _root = GlobalKey(), _scene = GlobalKey(), _bits = GlobalKey<BitsState>();
  final _keys = <String, GlobalKey>{};
  final _flights = <int, _Flight>{};
  final _misses = <String, int>{};
  int _flightNo = 0;

  /// The name it is remembered by.
  String get id;
  String get title;
  String get says;

  /// The recorded line of this step: a key of [roomLines], or an older line in its own words.
  String? get line => null;

  /// What the teacher says at the end; without it, she praises.
  List<String> get endLines => const [];

  /// The kind words at the end.
  String get praise;
  int get time => 2;
  int step = 0;
  bool over = false;
  String? _talk;
  double _rubbed = 0;
  Offset? _tool;
  bool near = false;

  /// The thing under the finger.
  String? held;
  int _run = 0;
  Timer? _idle, _voice;
  (Offset, Offset)? _hand;

  void init() {}
  List<Widget> stage(Size z);
  List<Thing> get things => const [];
  Widget? get tray => null;
  double trayHeight(bool short) => short ? 96 : 128;
  Rub? get rub => null;

  /// What is heard while rubbing.
  Fx get rubFx => Fx.splash;

  /// The thing has arrived, at [at] of the scene.
  void use(String thing, Offset at) {}

  /// Where a thing goes when it is only touched.
  Offset aim(String thing, Size z) => Offset(z.width * .5, z.height * .56);

  /// Its size there, compared with how it is held.
  double landing(String thing) => .5;

  /// Whether a thing let go at [at] stays. If not, it goes back to the tray.
  bool lands(String thing, Offset at, Size z) => true;

  /// A thing is held over the scene, or has left it.
  void moving(String thing, Offset at) {}
  void leaving() {}
  void tapped(Thing x) => fly(x);
  Widget heldView(Thing x) => x.view;

  /// What the hand takes; by default the first thing that can be used.
  String? get hinted => things.where((x) => !x.off && !x.gone).firstOrNull?.id;

  /// The way the hand goes over the scene, where there is no tray to take from.
  (Offset, Offset)? handOver(Size z) => null;
  Duration get handAfter => const Duration(milliseconds: 2600);
  void rubDone() {}
  void rubbing(double part) {}
  Offset? get toolAt => _tool;
  bool get again => true;
  Widget? get background => null;

  String t(String ar, String en) => app.t(ar, en);

  /// About her, about him.
  String g(String her, String him, String en, [String? enHim]) => boy ? app.t(him, enHim ?? en) : app.t(her, en);

  @override
  void initState() {
    super.initState();
    init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _begin();
    });
  }

  @override
  void dispose() {
    _idle?.cancel();
    _voice?.cancel();
    app.sound.stop();
    super.dispose();
  }

  /// A step begins: it is said, and after a while the hand shows it.
  void _begin() {
    _voice?.cancel();
    final l = line;
    if (l != null && !over) _voice = Timer(const Duration(milliseconds: 350), () => app.teacher.say([roomLines[l] ?? l]));
    waitForHand();
  }

  void waitForHand() {
    _idle?.cancel();
    if (_hand != null) setState(() => _hand = null);
    if (over) return;
    _idle = Timer(handAfter, () {
      if (!mounted || over || held != null) return;
      final way = _way();
      if (way != null) setState(() => _hand = way);
    });
  }

  (Offset, Offset)? _way() {
    final z = sceneSize, o = _sceneAt, rb = rub;
    if (rb != null) {
      final at = Offset(rb.at.dx * z.width, rb.at.dy * z.height), w = z.width * rb.radius * .7;
      return (o + at + Offset(w, 0), o + at - Offset(w, 0));
    }
    final over = handOver(z);
    if (over != null) return (o + over.$1, o + over.$2);
    final h = hinted, from = h == null ? null : _centerOf(h);
    return from == null ? null : (from, o + aim(h!, z));
  }

  RenderBox? _box(GlobalKey k) {
    final b = k.currentContext?.findRenderObject();
    return b is RenderBox && b.hasSize ? b : null;
  }

  /// How large a thing is under the finger: a hand on a tablet is no larger, but everything else is.
  double get heldSize => (sceneSize.width * .26).clamp(84, 160);

  Size get sceneSize => _box(_scene)?.size ?? const Size(300, 400);
  Offset get _sceneAt {
    final s = _box(_scene), r = _box(_root);
    return s == null || r == null ? Offset.zero : s.localToGlobal(Offset.zero, ancestor: r);
  }

  /// The middle of the picture of a thing in the tray.
  Offset? _centerOf(String thing) {
    final b = _box(_keys[thing] ?? GlobalKey()), r = _box(_root);
    return b == null || r == null ? null : b.localToGlobal(b.size.center(Offset.zero), ancestor: r);
  }

  void talk(String s) => setState(() => _talk = s);

  void next([int by = 1]) {
    if (!mounted) return;
    setState(() {
      step += by;
      _talk = null;
      _rubbed = 0;
      _tool = null;
    });
    _begin();
  }

  void later(int ms, VoidCallback f) {
    final my = _run;
    Timer(Duration(milliseconds: ms), () {
      if (mounted && my == _run && !over) f();
    });
  }

  /// Small things that fly up at a place of the scene.
  void bits(Offset at, Bit kind, int n, {double spread = 34}) => _bits.currentState?.burst(at, kind, n, spread: spread);

  /// Well done: a sound and stars.
  void cheer(Offset at, [Fx fx = Fx.ok]) {
    app.sound.fx(fx);
    bits(at, Bit.star, 9);
  }

  /// Not this one: it shakes, and nothing is lost.
  void refuse(String thing, [String? say]) {
    app.sound.fx(Fx.no);
    setState(() => _misses[thing] = (_misses[thing] ?? 0) + 1);
    if (say != null) talk(say);
  }

  void win() {
    if (over || !mounted) return;
    _idle?.cancel();
    _voice?.cancel();
    room.mark(id);
    app.sound.fx(Fx.clap);
    endLines.isEmpty ? app.teacher.praise() : app.teacher.say(endLines);
    setState(() {
      over = true;
      _talk = null;
      _hand = null;
    });
  }

  void _restart() {
    setState(() {
      _run++;
      over = false;
      step = 0;
      _talk = null;
      _rubbed = 0;
      _tool = null;
      init();
    });
    _begin();
  }

  // ---- the way of a thing ----

  bool flying(String thing) => _flights.values.any((f) => f.thing.id == thing);

  void fly(Thing x) {
    if (flying(x.id)) return;
    final z = sceneSize, to = aim(x.id, z), from = _centerOf(x.id);
    if (from == null) return use(x.id, to);
    _send(_Flight(x, from, _sceneAt + to, landing(x.id)), () => use(x.id, to));
  }

  void _send(_Flight f, VoidCallback then) {
    final n = ++_flightNo, my = _run;
    setState(() => _flights[n] = f);
    Timer(const Duration(milliseconds: _flightMs), () {
      if (!mounted) return;
      setState(() => _flights.remove(n));
      if (my == _run && !over) then();
    });
  }

  void _drop(DragTargetDetails<String> d) {
    final x = things.where((x) => x.id == d.data).firstOrNull;
    setState(() => near = false);
    if (x == null || x.off || x.gone) return;
    final at = _inScene(d.offset), z = sceneSize;
    if (lands(x.id, at, z)) return use(x.id, at);
    app.sound.fx(Fx.no);
    final back = _centerOf(x.id);
    if (back != null) _send(_Flight(x, _sceneAt + at, back, .8), () {});
  }

  /// The held thing is drawn a little above the finger; this is its middle.
  Offset _inScene(Offset corner) => (_box(_scene)?.globalToLocal(corner) ?? corner) + Offset(heldSize / 2, heldSize / 2);

  // ---- pictures ----

  /// The child close up: only the upper half is seen.
  Widget big(Size z, {Outfit? on, String face = ''}) => Positioned(
    left: z.width / 2 - z.height * 2.1 / 3,
    // at the end higher up, over the words
    top: z.height * (!over ? .06 : (boy ? -.08 : .01)),
    height: z.height * 2.1,
    child: Doll(on ?? indoors, face: face, boy: boy),
  );

  /// Where the mouth is when the child is seen close up.
  Offset get mouth => Offset(.5, .06 + 2.1 * (boy ? .283 : .268));
  Offset mouthIn(Size z) => Offset(z.width * mouth.dx, z.height * mouth.dy);

  Widget whole(Size z, {Outfit? on, String face = '', double x = .5, double height = .84, double lift = .01}) => Positioned(
    left: z.width * x - z.height * height / 3,
    bottom: z.height * lift,
    height: z.height * height,
    child: Doll(on ?? indoors, face: face, boy: boy),
  );

  /// No bag, hat, coat or scarf in the house.
  Outfit get indoors => boy ? room.on : ({...room.on}..removeWhere((k, _) => 'gtof'.contains(k)));

  /// Nobody goes out in pyjamas.
  Outfit outdoors(String his) {
    final on = room.on;
    if (!boy) return dressed(on) ? on : {'d': '2', 'h': '4', 's': '2'};
    return on['t'] == null || '17'.contains(on['t']!) ? {'t': his, 'b': his, 's': his, 'h': '1'} : on;
  }

  Widget center(Size z, String picture, {double size = .56, double y = .56}) {
    final s = min(z.width, z.height) * size;
    return Positioned(
      left: (z.width - s) / 2,
      top: z.height * y - s / 2,
      width: s,
      height: s,
      child: Image.asset(img(picture), fit: BoxFit.contain),
    );
  }

  /// A picture that covers the scene; things have their place in parts of it. [y] is what is kept when it is too high: 0 the
  /// top, 1 the bottom. [x] the same from left to right.
  Rect cover(Size z, {double ratio = .75, double x = .5, double y = 1}) {
    final w = max(z.width, z.height * ratio), h = w / ratio;
    return Rect.fromLTWH((z.width - w) * x, (z.height - h) * y, w, h);
  }

  Widget coverPicture(String picture, Rect at) => Positioned.fromRect(
    rect: at,
    child: Image.asset(img(picture), fit: BoxFit.fill, gaplessPlayback: true),
  );

  @override
  Widget build(BuildContext context) {
    App.of(context);
    final short = isShort(context), rb = over ? null : rub, list = over ? const <Thing>[] : things;
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 700,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) {
                _idle?.cancel();
                if (_hand != null) setState(() => _hand = null);
              },
              onPointerUp: (_) => waitForHand(),
              onPointerCancel: (_) => waitForHand(),
              child: Stack(
                key: _root,
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      TopBar(title: title, end: corner),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: RoomFrame(child: _view(rb, short)),
                        ),
                      ),
                      if (!over)
                        SizedBox(
                          height: trayHeight(short),
                          child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 8), child: rb != null ? _bar() : tray ?? trayOf(list)),
                        )
                      else
                        SizedBox(height: short ? 8 : 16),
                    ],
                  ),
                  for (final MapEntry(key: n, value: f) in _flights.entries)
                    TweenAnimationBuilder<double>(
                      key: ValueKey(n),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: _flightMs),
                      curve: Curves.easeInOut,
                      builder: (_, v, c) {
                        final at = Offset.lerp(f.from, f.to, v)! - Offset(0, 40 * sin(v * pi));
                        return Positioned(
                          left: at.dx - heldSize / 2,
                          top: at.dy - heldSize / 2,
                          width: heldSize,
                          height: heldSize,
                          child: IgnorePointer(
                            child: Transform.scale(scale: 1 + (f.end - 1) * v, child: c),
                          ),
                        );
                      },
                      child: ExcludeSemantics(child: heldView(f.thing)),
                    ),
                  if (_hand != null) HandGuide(key: ValueKey(_hand), from: _hand!.$1, to: _hand!.$2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// What stands at the end of the title, for example what was collected.
  Widget? get corner => null;
  Widget badge(String icon) => Image.asset(img(icon), width: isShort(context) ? 48 : 56, height: isShort(context) ? 48 : 56);

  Widget counter(int n, int of, {String? icon}) => Container(
    height: 42,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF5CF),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: goldLine, width: 2),
      boxShadow: const [BoxShadow(color: Color(0xFFB56737), offset: Offset(0, 3))],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        if (icon != null) Image.asset(img(icon), width: 24, height: 26),
        Text(app.store.of(n, of), style: disp(18, h: 1.2)),
      ],
    ),
  );

  Widget _view(Rub? rb, bool short) => LayoutBuilder(
    builder: (_, c) {
      final z = c.biggest;
      return DragTarget<String>(
        key: _scene,
        onWillAcceptWithDetails: (_) {
          if (!near) setState(() => near = true);
          return true;
        },
        onMove: (d) => moving(d.data, _inScene(d.offset)),
        onLeave: (_) {
          setState(() => near = false);
          leaving();
        },
        onAcceptWithDetails: _drop,
        builder: (_, _, _) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: rb == null ? null : (d) => _move(d.localPosition, z.width * .05, rb, z),
          onPanUpdate: rb == null ? null : (d) => _move(d.localPosition, d.delta.distance, rb, z),
          child: Stack(
            children: [
              Positioned.fill(child: background ?? Image.asset(img(roomPicture(time, boy)), fit: BoxFit.cover, gaplessPlayback: true)),
              ...stage(z),
              if (rb != null)
                () {
                  final s = z.width * .24, at = _tool ?? Offset(rb.at.dx * z.width + z.width * .2, rb.at.dy * z.height + z.height * .1);
                  return Positioned(
                    left: at.dx - s * .3,
                    top: at.dy - s * .3,
                    width: s,
                    height: s,
                    child: IgnorePointer(
                      child: _tool == null
                          ? Floaty(amount: 12, child: Image.asset(img(rb.tool), fit: BoxFit.contain))
                          : Image.asset(img(rb.tool), fit: BoxFit.contain),
                    ),
                  );
                }(),
              Positioned.fill(child: Bits(key: _bits)),
              Positioned(top: 8, left: 14, right: 14, child: IgnorePointer(child: Bubble(_talk ?? says))),
              if (over) const Positioned.fill(child: Confetti(count: 40)),
              if (over) Positioned(left: 10, right: 10, bottom: 10, child: _end(short)),
            ],
          ),
        ),
      );
    },
  );

  void _move(Offset p, double d, Rub rb, Size z) {
    final at = Offset(rb.at.dx * z.width, rb.at.dy * z.height), before = _rubbed;
    setState(() {
      _tool = p;
      if ((p - at).distance < rb.radius * z.width) _rubbed += min(d / z.width, .11);
    });
    if ((_rubbed * 2).floor() > (before * 2).floor()) app.sound.fx(rubFx);
    rubbing((_rubbed / rb.need).clamp(0, 1));
    if (before < rb.need && _rubbed >= rb.need) rubDone();
  }

  Widget _bar() => Row(
    children: [
      Image.asset(img(rub!.tool), width: 54),
      const SizedBox(width: 8),
      Expanded(child: progress((_rubbed / rub!.need).clamp(0, 1))),
      const SizedBox(width: 8),
      Image.asset(img('r/ui-check'), width: 44),
    ],
  );

  Widget progress(double v) => Center(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(3),
        color: goldLine,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: LinearProgressIndicator(value: v, minHeight: 24, color: good, backgroundColor: const Color(0xFFFFF7DA)),
        ),
      ),
    ),
  );

  Widget trayOf(List<Thing> l) {
    Widget row(Iterable<Thing> l) => Row(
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
    if (l.length < 7) return row(l);
    return Column(
      children: [
        Expanded(child: row(l.take(l.length ~/ 2))),
        const SizedBox(height: 6),
        Expanded(child: row(l.skip(l.length ~/ 2))),
      ],
    );
  }

  Widget _thing(Thing x) {
    final view = AnimatedScale(scale: x.scale, duration: const Duration(milliseconds: 250), child: x.view);
    final box = Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: x.next ? const [nextFill, sun] : const [Colors.white, Color(0xFFFFF1CF)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: x.next ? nextEdge : goldLine, width: 2),
        boxShadow: const [BoxShadow(color: Color(0xFFAE6036), offset: Offset(0, 3))],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              Expanded(child: Center(child: view)),
              if (x.label.isNotEmpty) SizedBox(height: 24, child: FitText(x.label, lines: 2, max: 17, min: 6, style: (z) => disp(z, h: 1.1))),
            ],
          ),
          if (x.count > 1)
            PositionedDirectional(
              top: -2,
              start: -2,
              child: CircleAvatar(
                radius: 13,
                backgroundColor: ink,
                child: Text(app.store.num(x.count), style: disp(16, color: Colors.white, h: 1.15)),
              ),
            ),
        ],
      ),
    );
    if (x.off || x.gone) {
      return Opacity(
        opacity: x.gone ? .18 : .5,
        child: IgnorePointer(child: box),
      );
    }
    final away = flying(x.id);
    return Shake(
      times: _misses[x.id] ?? 0,
      child: Draggable<String>(
        key: _keys[x.id] ??= GlobalKey(),
        data: x.id,
        maxSimultaneousDrags: away ? 0 : 1,
        onDragStarted: () {
          app.sound.fx(Fx.tap);
          setState(() => held = x.id);
        },
        onDragEnd: (_) {
          if (mounted) setState(() => held = null);
        },
        // seen above the finger, not under it
        dragAnchorStrategy: (_, _, _) => Offset(heldSize / 2, heldSize * .78),
        feedback: SizedBox(width: heldSize, height: heldSize, child: heldView(x)),
        childWhenDragging: Opacity(opacity: .3, child: box),
        child: Opacity(
          opacity: away && x.count < 2 ? .3 : 1,
          child: Press(
            label: x.label.isEmpty ? x.id : x.label,
            onTap: () => tapped(x),
            child: x.next ? Pulse(child: box) : box,
          ),
        ),
      ),
    );
  }

  Widget _end(bool short) {
    final gift = !boy && room.todayPlay.$1 == id && room.giftDue, nextStep = stepAfter(room, id, Room.now), h = short ? 48.0 : 58.0;
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: short ? 42 : 52,
            child: FitText(
              praise,
              lines: 2,
              max: short ? 20 : 24,
              min: 9,
              style: (z) => disp(z, w: FontWeight.w600, h: 1.35),
            ),
          ),
          const SizedBox(height: 8),
          if (gift) ...[
            TapHint(
              child: BigButton(
                text: t('اختاري هدية الأسبوع', 'Choose this week\'s gift'),
                picture: 'r/ui-gift',
                height: short ? 54 : 66,
                onTap: () => Navigator.pushReplacement(context, rise<void>(const GiftBoxScreen())),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (nextStep != null) ...[
            TapHint(
              child: BigButton(
                text: t(nextStep.$3, nextStep.$4),
                color: gift ? Colors.white : null,
                picture: nextStep.$2.contains('/') ? nextStep.$2 : 'r/hb-clothes',
                height: short ? 54 : 66,
                onTap: () => Navigator.pop(context, nextStep.$1),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              if (again)
                Expanded(
                  child: BigButton(text: t('مرة أخرى', 'Again'), height: h, color: Colors.white, onTap: _restart),
                ),
              if (again) const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  text: t('غرفتي', 'My room'),
                  height: h,
                  color: gift || nextStep != null ? Colors.white : null,
                  onTap: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// A little foam that stays where it was rubbed, at [at] in parts of the scene.
  Widget foam(Size z, Offset at) {
    final d = z.width * (.035 + .02 * ((at.dx * 97) % 1));
    return Positioned(
      left: at.dx * z.width - d / 2,
      top: at.dy * z.height - d / 2,
      width: d,
      height: d,
      child: const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(center: Alignment(-.35, -.35), colors: [Colors.white, Color(0xFFDCEFFA)]),
            boxShadow: [BoxShadow(color: Color(0x33507A99), blurRadius: 2, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }

  /// One large button in the place of the tray, with the hand on it.
  Widget one(String text, VoidCallback f, {String picture = 'r/ui-check'}) => Center(
    child: TapHint(
      child: BigButton(text: text, picture: picture, height: isShort(context) ? 60 : 76, onTap: f),
    ),
  );
}
