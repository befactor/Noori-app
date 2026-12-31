import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'room_base.dart';

class PlantScreen extends StatefulWidget {
  const PlantScreen({super.key});
  @override
  State<PlantScreen> createState() => _PlantState();
}

/// Each tool does its work where the finger holds it: digging, seeds, covering, watering, and the sun at the end.
class _PlantState extends PlayState<PlantScreen> {
  static const _tools = [
    ('spade', 'r/ho-spade', 'المجرفة', 'Spade'),
    ('seeds', 'r/ho-seeds', 'البذور', 'Seeds'),
    ('can', 'r/ho-can', 'الماء', 'Water'),
    ('sun', 'r/gd-sun', 'الشمس', 'Sun'),
  ];
  static const _steps = [
    ('spade', 'احفري حفرة: حركي المجرفة على التراب', 'احفر حفرة: حرك المجرفة على التراب', 'Dig a hole: move the spade over the soil', 3.0),
    ('seeds', 'ضعي البذور في الحفرة', 'ضع البذور في الحفرة', 'Put the seeds in the hole', 1.0),
    ('spade', 'غطي البذور بالتراب', 'غط البذور بالتراب', 'Cover the seeds with soil', 3.0),
    ('can', 'اسقي البذور بالماء', 'اسق البذور بالماء', 'Water the seeds', 3.2),
    ('sun', 'ضعي الشمس في السماء لتكبر الزهرة', 'ضع الشمس في السماء لتكبر الزهرة', 'Put the sun in the sky so the flower grows', 1.0),
  ];
  static const _hues = [0.0, 55.0, -35.0, 100.0, -70.0, 170.0];

  /// How far this step is, 0 to 1.
  double _p = 0;
  int _kind = 0;
  bool _sun = false, _busy = false;
  Offset? _last;
  DateTime _sound = DateTime(0);
  Timer? _still, _alone;

  /// The tool that works by itself after a touch.
  Offset? _self;

  /// What the held tool does: 0 nothing, 1 works, 2 is done and gone.
  final _work = ValueNotifier<int>(0);

  @override
  String get id => 'plant';
  @override
  String? get line => 'plant$step';
  @override
  Widget get corner => badge('r/rt-garden');
  @override
  String get title => t('الزراعة', 'Planting');
  @override
  void init() {
    _still?.cancel();
    _alone?.cancel();
    _p = 0;
    _kind = room.times('plant') % 6;
    _sun = _busy = false;
    _self = _last = null;
  }

  @override
  void dispose() {
    _still?.cancel();
    _alone?.cancel();
    super.dispose();
  }

  String get _need => _steps[step].$1;
  @override
  String get says => over ? t('كبرت زهرتك!', 'Your flower has grown!') : g(_steps[step].$2, _steps[step].$3, _steps[step].$4);
  @override
  String get praise => t('من يزرع خيرا يحصد خيرا', 'Who plants good will harvest good');
  @override
  Duration get handAfter => const Duration(milliseconds: 1800);

  double _size(Size z) => min(z.width * .66, z.height * .5);
  Offset _spot(Size z) => Offset(z.width * .5, z.height * .66);
  @override
  Offset aim(String thing, Size z) => thing == 'sun' ? Offset(z.width * .8, z.height * .26) : _spot(z) + Offset(_size(z) * .18, -_size(z) * .12);
  @override
  String? get hinted => _busy ? null : _need;

  // ---- the work ----

  @override
  void moving(String thing, Offset at) {
    if (_busy || thing != _need) {
      if (!_busy && _work.value == 1) _work.value = 0;
      return;
    }
    if (thing == 'sun') return;
    final z = sceneSize, on = (at - _spot(z)).distance < _size(z) * .75;
    _work.value = on ? 1 : 0;
    final d = _last == null ? 0.0 : (at - _last!).distance;
    _last = at;
    if (!on) return _still?.cancel();
    _do(min(d / z.width, .11) * 1.1, at);
    // held still over the place, it works on, only slower
    if (!(_still?.isActive ?? false)) {
      _still = Timer.periodic(const Duration(milliseconds: 130), (x) {
        if (held == null || _busy || _last == null) return x.cancel();
        _do(.07, _last!);
      });
    }
  }

  @override
  void leaving() {
    _still?.cancel();
    if (_work.value == 1) _work.value = 0;
  }

  void _do(double d, Offset at) {
    if (_busy || over || !mounted) return;
    final can = _need == 'can', seeds = _need == 'seeds';
    setState(() => _p = min(1, _p + d / _steps[step].$5));
    final now = DateTime.now();
    if (now.difference(_sound).inMilliseconds > 170) {
      _sound = now;
      app.sound.fx(can ? Fx.splash : Fx.pop);
      final tip =
          at +
          (can
              ? Offset(-heldSize * .46, 4)
              : seeds
              ? Offset(0, heldSize * .42)
              : Offset(-heldSize * .35, heldSize * .38));
      bits(
        tip,
        can
            ? Bit.drop
            : seeds
            ? Bit.seed
            : Bit.soil,
        can ? 9 : 6,
        spread: can ? 12 : 14,
      );
    }
    if (_p >= 1) _done();
  }

  void _done() {
    if (_busy) return;
    _busy = true;
    _still?.cancel();
    _alone?.cancel();
    if (held != null) _work.value = 2;
    setState(() => _self = null);
    cheer(_spot(sceneSize));
    later(_need == 'can' ? 800 : 500, () {
      _p = 0;
      _busy = false;
      _last = null;
      if (step < 4) return next();
      room.grow(_kind);
      win();
    });
  }

  /// A thing let go: only the sun stays where it was put.
  @override
  void use(String thing, Offset at) {
    _still?.cancel();
    _work.value = 0;
    if (thing == 'sun' && _need == 'sun' && !_busy) _shine();
  }

  void _shine() {
    _busy = true;
    setState(() => _sun = true);
    cheer(aim('sun', sceneSize));
    _alone = Timer.periodic(const Duration(milliseconds: 60), (x) {
      if (!mounted || over) return x.cancel();
      setState(() => _p = min(1, _p + .035));
      if (_p >= 1) {
        x.cancel();
        _busy = false;
        _done();
      }
    });
  }

  @override
  void tapped(Thing x) {
    if (_busy || _self != null) return;
    if (x.id != _need) return refuse(x.id);
    if (x.id == 'sun') return fly(x);
    // a touch: the tool goes there and works by itself
    final at = aim(x.id, sceneSize);
    var n = 0;
    setState(() => _self = at);
    _alone = Timer.periodic(const Duration(milliseconds: 150), (x) {
      if (!mounted || over || _busy) return x.cancel();
      setState(() => _self = at + Offset(n.isEven ? 14 : -14, (n % 3) * 5));
      if (n++ > 0) _do(_steps[step].$5 * .15, _self!);
    });
  }

  // ---- pictures ----

  Widget _flower(int kind) => ColorFiltered(
    colorFilter: hueShift(_hues[kind % 6]),
    child: Image.asset(img('r/ho-flower'), fit: BoxFit.contain),
  );

  Widget _toolView(String id, bool works) {
    final pic = Image.asset(img(_tools.firstWhere((x) => x.$1 == id).$2), fit: BoxFit.contain);
    return switch (id) {
      'spade' => _Wiggle(on: works, from: 0, to: -.32, ms: 340, child: pic),
      'seeds' => _Wiggle(on: works, from: 2.4, to: 2.7, ms: 260, child: pic),
      'can' => _Wiggle(on: works, from: works ? -.55 : -.2, to: works ? -.65 : -.2, ms: 500, child: pic),
      _ => pic,
    };
  }

  @override
  Widget heldView(Thing x) => ValueListenableBuilder(
    valueListenable: _work,
    builder: (_, v, _) => AnimatedOpacity(
      opacity: v == 2 ? 0 : 1,
      duration: const Duration(milliseconds: 250),
      child: Transform.scale(scale: 1.25, child: _toolView(x.id, v == 1)),
    ),
  );

  @override
  Widget get background => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF8FD3F7), Color(0xFFD8F2FF), Color(0xFFA9DB86), Color(0xFF8CCB6B)],
        stops: [0, .32, .32, 1],
      ),
    ),
  );

  Widget _part(String p, double scale, {double show = 1, Alignment at = Alignment.center, Offset by = Offset.zero, double s = 1}) => Positioned.fill(
    child: Transform.translate(
      offset: by * s,
      child: Transform.scale(
        scale: scale,
        alignment: at,
        child: Opacity(
          opacity: show.clamp(0, 1),
          child: Image.asset(img('r/ho-$p'), gaplessPlayback: true, fit: BoxFit.contain),
        ),
      ),
    ),
  );

  Widget _place(double s) {
    const low = Offset(0, .2), root = Alignment(0, .72);
    final k = _p, late0 = ((k - .35) / .65).clamp(0.0, 1.0);
    return Stack(
      clipBehavior: Clip.none,
      children: switch (step) {
        0 => [_part('hole', .12 + k * .88, show: k * 6, by: low, s: s)],
        1 => [
          _part('hole', 1, by: low, s: s),
          for (var i = 0; i < 4; i++)
            if (k * 4 > i)
              Positioned(
                left: s * (.36 + i * .08),
                top: s * (.66 + (i.isOdd ? .03 : 0)),
                width: s * .05,
                height: s * .08,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFF0C27A),
                    borderRadius: BorderRadius.all(Radius.elliptical(20, 30)),
                    boxShadow: [BoxShadow(color: Color(0x88603A10), offset: Offset(1, 2), blurRadius: 1)],
                  ),
                ),
              ),
        ],
        2 => [_part('hole', 1 - k * .5, show: 1.2 - k, by: low, s: s), _part('mound', .3 + k * .7, show: k * 3, by: low, s: s)],
        3 => [
          _part('mound', 1, show: 1 - late0, by: low, s: s),
          Positioned(
            left: s * .04,
            right: s * .04,
            top: s * .6,
            height: s * .26,
            child: Opacity(
              opacity: k * .4,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.elliptical(200, 60)),
                  gradient: RadialGradient(radius: 1.2, colors: [Color(0xFF2A1206), Color(0x002A1206)]),
                ),
              ),
            ),
          ),
          _part('sprout', max(.01, late0), show: late0 * 5, at: root),
        ],
        _ => [
          if (k < .25) _part('sprout', 1, show: 1 - k * 4, at: root),
          if (k < .9) _part('bud', k < .6 ? max(.05, k / .6) : 1.0, show: k < .6 ? k * 4 : (1 - k) * 2.5, at: root),
          Positioned.fill(
            child: Transform.scale(
              scale: max(.01, (k - .5) * 2) * 1.35,
              alignment: root,
              child: Opacity(opacity: ((k - .5) * 6).clamp(0, 1), child: _flower(_kind)),
            ),
          ),
        ],
      },
    );
  }

  @override
  List<Widget> stage(Size z) {
    final s = _size(z),
        c = _spot(z),
        garden = room.garden,
        bed = Rect.fromLTWH(z.width * .02, over ? z.height * .16 : z.height * .34, z.width * .96, z.height * (over ? .5 : .7));
    return [
      Positioned.fromRect(
        rect: bed,
        child: Image.asset(img('r/hb-garden-bg'), fit: BoxFit.fill),
      ),
      Positioned(
        right: z.width * .06,
        top: z.height * .14,
        width: z.width * .24,
        child: AnimatedScale(
          scale: _sun ? 1 : 0,
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          child: Floaty(amount: 4, tilt: .1, child: Image.asset(img('r/gd-sun'), fit: BoxFit.contain)),
        ),
      ),
      if (over)
        Positioned.fromRect(
          rect: Rect.fromLTRB(z.width * .1, bed.top + bed.height * .06, z.width * .9, bed.bottom - bed.height * .08),
          child: LayoutBuilder(
            builder: (_, c) {
              final l = garden.length > 12 ? garden.sublist(garden.length - 12) : garden, cols = l.length < 5 ? 2 : 4, rows = max(2, (l.length / cols).ceil());
              final side = min(c.maxWidth / cols, c.maxHeight / rows);
              return Wrap(
                alignment: WrapAlignment.center,
                runAlignment: WrapAlignment.center,
                children: [for (final g in l) SizedBox(width: side, height: side, child: _flower(g))],
              );
            },
          ),
        )
      else ...[
        Positioned(left: c.dx - s / 2, top: c.dy - s / 2, width: s, height: s, child: _place(s)),
        if (step == 4 && !_sun)
          // where the sun goes
          Positioned(
            right: z.width * .06,
            top: z.height * .14,
            width: z.width * .24,
            child: Pulse(
              child: AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0x66FFE27A),
                    border: Border.all(color: const Color(0xFFFFC23D), width: 4),
                  ),
                ),
              ),
            ),
          ),
        if (_self != null)
          Positioned(
            left: _self!.dx - heldSize / 2,
            top: _self!.dy - heldSize / 2,
            width: heldSize,
            height: heldSize,
            child: IgnorePointer(child: Transform.scale(scale: 1.25, child: _toolView(_need, true))),
          ),
      ],
    ];
  }

  @override
  List<Thing> get things => [
    for (final x in _tools) Thing(x.$1, picture: x.$2, label: t(x.$3, x.$4), next: !_busy && x.$1 == _need, scale: x.$1 == _need ? 1 : .82),
  ];
}

/// Rocks a tool to and fro while it works.
class _Wiggle extends StatefulWidget {
  const _Wiggle({required this.on, required this.from, required this.to, required this.ms, required this.child});
  final bool on;
  final double from, to;
  final int ms;
  final Widget child;
  @override
  State<_Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<_Wiggle> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.ms),
  );
  @override
  void initState() {
    super.initState();
    if (widget.on) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Wiggle old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) widget.on ? _c.repeat(reverse: true) : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, c) => Transform.rotate(angle: widget.from + (widget.to - widget.from) * _c.value, child: c),
  );
}

/// Turns the colours of a picture.
ColorFilter hueShift(double deg) {
  final a = deg * pi / 180, c = cos(a), s = sin(a);
  return ColorFilter.matrix([
    .213 + c * .787 - s * .213,
    .715 - c * .715 - s * .715,
    .072 - c * .072 + s * .928,
    0,
    0, //
    .213 - c * .213 + s * .143,
    .715 + c * .285 + s * .140,
    .072 - c * .072 - s * .283,
    0,
    0,
    .213 - c * .213 - s * .787,
    .715 - c * .715 + s * .715,
    .072 + c * .928 + s * .072,
    0,
    0,
    0, 0, 0, 1, 0,
  ]);
}
