import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/room.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'room_base.dart';

class CookScreen extends StatefulWidget {
  const CookScreen({super.key});
  @override
  State<CookScreen> createState() => _CookState();
}

/// One of the many small pieces of sugar: where on the cake (parts of its picture), how it is turned, its colour, and the
/// handful it fell with.
typedef Sprinkle = ({Offset at, double turn, int color, int batch});

/// Everything into the bowl, stirring until it is batter, the oven, and decorating.
class _CookState extends PlayState<CookScreen> with SingleTickerProviderStateMixin {
  static const _need = {'egg': 2, 'milk': 1, 'flour': 1, 'butter': 1};
  static const _names = {'egg': ('البيض', 'Eggs'), 'milk': ('الحليب', 'Milk'), 'flour': ('الطحين', 'Flour'), 'butter': ('الزبدة', 'Butter')};
  static const _toppings = {
    'strawberry': ('الفراولة', 'Strawberry'),
    'cherry': ('الكرز', 'Cherry'),
    'blueberry': ('التوت', 'Blueberry'),
    'choco': ('الشوكولاتة', 'Chocolate'),
    'heart': ('القلب', 'Heart'),
    'sprinkles': ('الرشات', 'Sprinkles'),
  };

  /// What is in the bowl, in the order it was put in.
  final _in = <String>[];
  double _mixed = 0, _turned = 0;
  Offset? _whisk;
  final _tops = <(String, Offset)>[];
  final _sugar = <Sprinkle>[];
  int _batch = 0;
  Offset? _shaken;

  /// Stirs by itself for a moment when the bowl is only touched.
  late final _auto = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..addListener(_autoStir);
  double _autoLast = 0;

  @override
  void dispose() {
    _auto.dispose();
    super.dispose();
  }

  @override
  String get id => 'cook';
  @override
  String? get line => const ['cook0', 'cook1', 'cook2', null, 'cook4'][step];
  @override
  Widget get corner => badge('r/rt-cook');
  @override
  String get title => t('الطبخ', 'Cooking');
  @override
  void init() {
    _in.clear();
    _tops.clear();
    _sugar.clear();
    _mixed = _turned = 0;
    _whisk = _shaken = null;
    _batch = 0;
  }

  int _left(String k) => _need[k]! - _in.where((x) => x == k).length;

  @override
  String get says => over
      ? t('كعكة لذيذة، الحمد لله!', 'A delicious cake, alhamdulillah!')
      : switch (step) {
          0 => g('ضعي المقادير في الوعاء', 'ضع المقادير في الوعاء', 'Put everything into the bowl'),
          1 => g('حركي المضرب لتخلطي العجين', 'حرك المضرب لتخلط العجين', 'Move the whisk to mix the batter'),
          2 => g('أدخلي العجين إلى الفرن', 'أدخل العجين إلى الفرن', 'Put the batter in the oven'),
          3 => t('الكعكة تنضج الآن', 'The cake is baking'),
          _ => g('زيني الكعكة كما تحبين', 'زين الكعكة كما تحب', 'Decorate the cake as you like'),
        };
  @override
  String get praise => g('خبزت كعكة لأهلك بيديك', 'خبزت كعكة لأهلك بيديك', 'You baked a cake for your family');

  // ---- places ----

  double _bowlSize(Size z) => min(z.width, z.height * .68);
  Rect _bowl(Size z) {
    final s = _bowlSize(z);
    return Rect.fromLTWH((z.width - s) / 2, z.height * .98 - s * .88, s, s);
  }

  Offset _inBowl(Size z) => _bowl(z).topLeft + const Offset(.5, .33) * _bowlSize(z);
  Rect _oven(Size z) {
    final s = min(z.width * .92, z.height * .74);
    return Rect.fromLTWH((z.width - s) / 2, z.height * .99 - s * .95, s, s);
  }

  Rect _cake(Size z) {
    final s = over ? min(z.width * .4, z.height * .24) : min(z.width * .94, z.height * .72);
    return over
        ? Rect.fromLTWH(z.width * .5 - s / 2, z.height * (boy ? .53 : .6) - s / 2, s, s)
        : Rect.fromLTWH((z.width - s) / 2, z.height * .54 - s / 2, s, s);
  }

  /// The top of the cake in its picture is an ellipse, and its side goes down from there.
  static bool _onTop(Offset p) => pow((p.dx - .5) / .44, 2) + pow((p.dy - .33) / .2, 2) <= 1;
  static bool _onCake(Offset p) => _onTop(p) || (p.dy > .33 && (p.dx - .5).abs() < .44 && p.dy < .6 + .2 * sqrt(max(0, 1 - pow((p.dx - .5) / .45, 2))));

  static const _spots = [
    Offset(.5, .32),
    Offset(.25, .34),
    Offset(.74, .36),
    Offset(.38, .21),
    Offset(.61, .2),
    Offset(.39, .45),
    Offset(.62, .46),
    Offset(.15, .27),
    Offset(.85, .27),
    Offset(.5, .5),
    Offset(.28, .22),
  ];

  @override
  Offset aim(String thing, Size z) {
    if (step == 0) return _inBowl(z);
    if (step == 2) return _oven(z).topLeft + const Offset(.5, .6) * _oven(z).width;
    // here and there on the cake
    final c = _cake(z), n = _tops.length + _batch;
    return c.topLeft + _spots[n % _spots.length] * c.width;
  }

  @override
  double landing(String thing) => step == 4 ? _cake(sceneSize).width * .17 / heldSize : .45;
  @override
  Duration get handAfter => step == 1 ? const Duration(milliseconds: 1500) : super.handAfter;
  @override
  (Offset, Offset)? handOver(Size z) => step != 1 ? null : (_inBowl(z) + Offset(_bowlSize(z) * .22, 0), _inBowl(z) - Offset(_bowlSize(z) * .22, 0));

  // ---- putting in ----

  @override
  void use(String thing, Offset at) {
    final z = sceneSize;
    if (step == 0) {
      app.sound.fx(thing == 'milk' ? Fx.splash : Fx.pop);
      bits(_inBowl(z), thing == 'flour' ? Bit.flour : Bit.star, thing == 'flour' ? 16 : 7, spread: 40);
      setState(() => _in.add(thing));
      if (_in.length == 5) later(900, next);
    } else if (step == 2) {
      cheer(_oven(z).center);
      next();
      for (var i = 0; i < 5; i++) {
        later(300 + i * 400, () => bits(_oven(sceneSize).topCenter + const Offset(0, 14), Bit.steam, 3, spread: 50));
      }
      later(3300, () {
        cheer(_oven(sceneSize).center);
        next();
      });
    } else if (step == 4) {
      final c = _cake(z);
      var p = (at - c.topLeft) / c.width;
      if (thing == 'sprinkles') return _shake(p, 26);
      // what is let go beside the cake still lands on it
      p = Offset(p.dx.clamp(.14, .86), p.dy.clamp(.16, .74));
      if (_tops.length < 16) setState(() => _tops.add((thing, p)));
      cheer(at);
    }
  }

  /// A handful of sugar falls around the place; what misses the cake is not there.
  void _shake(Offset p, int n) {
    if (_sugar.length > 420) return;
    app.sound.fx(Fx.drop);
    setState(() {
      _batch++;
      for (var i = 0; i < n; i++) {
        final a = r.nextDouble() * 2 * pi, d = .15 * sqrt(r.nextDouble()), at = p + Offset(cos(a) * d, sin(a) * d * .62);
        if (_onCake(at)) _sugar.add((at: at, turn: r.nextDouble() * pi, color: r.nextInt(6), batch: _batch));
      }
    });
  }

  @override
  void moving(String thing, Offset at) {
    if (step != 4 || thing != 'sprinkles') return;
    // the jar is held upside down and pours while it moves over the cake
    final c = _cake(sceneSize), p = (at + const Offset(0, 40) - c.topLeft) / c.width;
    if (_shaken != null && (p - _shaken!).distance < .07 || !_onCake(p)) return;
    _shaken = p;
    _shake(p, 9);
  }

  @override
  Widget heldView(Thing x) => x.id == 'sprinkles' ? Transform.rotate(angle: 2.6, child: x.view) : x.view;

  // ---- stirring ----

  void _stir(Offset p, double d, Size z) {
    if (step != 1) return;
    final s = _bowlSize(z), c = _inBowl(z), before = _mixed, q = Offset((p.dx - c.dx) / (s * .36), (p.dy - c.dy) / (s * .11));
    setState(() {
      // the whisk stays in the bowl
      _whisk = q.distance > 1 ? q / q.distance : q;
      if (_mixed < 1) {
        _mixed = min(1, _mixed + min(d / z.width, .11) / 5.5);
        _turned += min(d / z.width, .11) * 1.7;
      }
    });
    if ((_mixed * 12).floor() > (before * 12).floor()) app.sound.fx(Fx.splash);
    if (before < 1 && _mixed >= 1) {
      cheer(c, Fx.ok);
      later(1100, next);
    }
  }

  void _autoStir() {
    final z = sceneSize, v = _auto.value, a = v * 2 * pi, c = _inBowl(z), s = _bowlSize(z);
    _stir(c + Offset(cos(a) * s * .22, sin(a) * s * .07), (v - _autoLast).clamp(0, 1) * z.width * .75, z);
    _autoLast = v;
  }

  /// She cooks in her apron, whatever she wears; nothing in the room is changed for it.
  Outfit get _cook {
    if (boy) return room.on;
    final on = indoors;
    return {
      ...dressed(on) && on['p'] == null && on['w'] == null ? on : const {'d': '2', 'h': '4', 's': '2'},
      'a': '1',
    };
  }

  // ---- the scene ----

  @override
  Widget get background => Image.asset(img('r/hb-cook-bg'), fit: BoxFit.cover);

  Widget _bowlView(double s) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(child: Image.asset(img('r/ho-bowl'), fit: BoxFit.contain)),
      Positioned.fill(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(_in.length),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutBack,
          builder: (_, v, _) => CustomPaint(painter: BowlPainter(_in, v, _mixed, _turned)),
        ),
      ),
    ],
  );

  Widget _cakeView(double s) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(child: Image.asset(img('r/ho-cake'), fit: BoxFit.contain)),
      Positioned.fill(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(_batch),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeIn,
          builder: (_, v, _) => CustomPaint(painter: SprinklePainter(_sugar, _batch, v)),
        ),
      ),
      for (final x in [..._tops]..sort((a, b) => a.$2.dy.compareTo(b.$2.dy)))
        Positioned(
          left: (x.$2.dx - .085) * s,
          top: (x.$2.dy - .1) * s,
          width: s * .17,
          height: s * .17,
          child: Stack(
            children: [
              Align(
                alignment: const Alignment(0, .92),
                child: Container(
                  width: s * .12,
                  height: s * .04,
                  decoration: BoxDecoration(color: const Color(0x55602A05), borderRadius: BorderRadius.all(Radius.elliptical(s * .06, s * .02))),
                ),
              ),
              Positioned.fill(child: Image.asset(img('r/ho-${x.$1}'), fit: BoxFit.contain)),
            ],
          ),
        ),
    ],
  );

  @override
  List<Widget> stage(Size z) {
    if (step == 4 || over) {
      final c = _cake(z);
      return [
        // the cook holds the cake
        if (over) whole(z, on: _cook, face: 'joy', height: .74, lift: boy ? .22 : .14),
        Positioned.fromRect(rect: c, child: _cakeView(c.width)),
        if (!over && _tops.length + _batch > 2)
          Positioned(
            left: z.width * .12,
            right: z.width * .12,
            bottom: 8,
            child: TapHint(
              after: const Duration(seconds: 5),
              child: Pulse(
                child: BigButton(text: t('الكعكة جاهزة!', 'The cake is ready!'), picture: 'r/ui-check', height: isShort(context) ? 52 : 62, onTap: win),
              ),
            ),
          ),
      ];
    }
    if (step > 1) {
      final o = _oven(z), s = o.width;
      return [
        Positioned.fromRect(
          rect: o,
          child: Image.asset(img('r/ho-oven'), fit: BoxFit.contain),
        ),
        if (step == 3)
          Positioned(
            left: o.left + s * .155,
            top: o.top + s * .44,
            width: s * .685,
            height: s * .325,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(s * .05),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 3000),
                builder: (_, v, _) => Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [Color.lerp(const Color(0x00FFB020), const Color(0xAAFFC24A), .5 + .5 * sin(v * 18))!, const Color(0x00FFB020)],
                          ),
                        ),
                      ),
                    ),
                    // it is flat and pale at first, then it rises and turns golden
                    Positioned(
                      left: s * .14,
                      width: s * .4,
                      bottom: -s * .02,
                      height: s * .4 * (.34 + .5 * Curves.easeInOut.transform(v)),
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(const Color(0xFFFFEBB8).withValues(alpha: .7 * (1 - v)), BlendMode.srcATop),
                        child: Image.asset(img('r/ho-cake'), fit: BoxFit.fill),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (near)
          Positioned(
            left: o.left + s * .155,
            top: o.top + s * .44,
            width: s * .685,
            height: s * .325,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * .05),
                boxShadow: glow.map((b) => BoxShadow(color: b.color.withValues(alpha: .5), spreadRadius: b.spreadRadius, blurRadius: 12)).toList(),
              ),
            ),
          ),
      ];
    }
    final b = _bowl(z), s = b.width, c = _inBowl(z), q = _whisk ?? const Offset(.25, .1), tip = c + Offset(q.dx * s * .34, q.dy * s * .1), w = s * .62;
    return [
      Positioned.fromRect(rect: b, child: _bowlView(s)),
      if (step == 1) ...[
        // the wires are in the batter, the handle leans to the right
        Positioned(
          left: tip.dx - w * .2,
          top: tip.dy - w * .82,
          width: w,
          height: w,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: q.dx * .18,
              alignment: const Alignment(-.6, .64),
              child: Transform.rotate(
                angle: pi,
                child: Image.asset(img('r/ho-whisk'), fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        Positioned(
          left: tip.dx - s * .12,
          top: tip.dy - s * .028,
          width: s * .24,
          height: s * .066,
          child: IgnorePointer(child: CustomPaint(painter: _DipPainter(Color.lerp(const Color(0xFFFFF7E6), batter, _mixed)!))),
        ),
        Positioned.fill(
          key: const ValueKey('finger'),
          child: Semantics(
            button: true,
            label: t('الوعاء', 'The bowl'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => _stir(d.localPosition, 12, z),
              onPanUpdate: (d) => _stir(d.localPosition, d.delta.distance, z),
              onTap: () {
                if (_auto.isAnimating) return;
                _autoLast = 0;
                _auto.forward(from: 0);
              },
            ),
          ),
        ),
      ],
    ];
  }

  @override
  List<Thing> get things => switch (step) {
    0 => [for (final MapEntry(key: k, value: n) in _names.entries) Thing(k, picture: 'r/ho-$k', label: t(n.$1, n.$2), count: _left(k), gone: _left(k) < 1)],
    2 => [
      Thing(
        'bowl',
        child: AspectRatio(aspectRatio: 1, child: LayoutBuilder(builder: (_, c) => _bowlView(c.maxWidth))),
        label: t('العجين', 'The batter'),
        next: true,
      ),
    ],
    4 => [for (final MapEntry(key: k, value: n) in _toppings.entries) Thing(k, picture: 'r/ho-$k', label: t(n.$1, n.$2))],
    _ => const [],
  };
  @override
  Widget? get tray => switch (step) {
    1 => Row(
      children: [
        Image.asset(img('r/ho-whisk'), width: 54),
        const SizedBox(width: 8),
        Expanded(child: progress(_mixed)),
        const SizedBox(width: 8),
        Image.asset(img('r/ui-check'), width: 44),
      ],
    ),
    3 => Center(
      child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 3300), builder: (_, v, _) => progress(v)),
    ),
    _ => null,
  };
}

/// The colour everything becomes when it is stirred.
const batter = Color(0xFFF7D98C);

/// What is in the bowl, seen in its opening: milk, flour, eggs and butter lie there as they were put in, are drawn out into
/// bands while the whisk goes round, and end as one smooth batter.
class BowlPainter extends CustomPainter {
  BowlPainter(List<String> things, this.pop, this.mixed, this.turned) : things = [...things];
  final List<String> things;

  /// How far the last thing has arrived, how much is mixed, and how far it was turned.
  final double pop, mixed, turned;

  static const _white = Color(0xFFFFFBF2), _yolk = Color(0xFFFFA51F), _butter = Color(0xFFFFD84D), _flour = Color(0xFFFFFFFF);

  /// Places in the round of the bowl: -1 to 1.
  static const _at = {
    'milk': [Offset(0, 0)],
    'flour': [Offset(-.36, -.16)],
    'egg': [Offset(.5, .26), Offset(.02, .5)],
    'butter': [Offset(.34, -.52)],
  };

  @override
  void paint(Canvas canvas, Size z) {
    if (things.isEmpty) return;
    final s = z.width, n = things.length - 1 + pop.clamp(0.0, 1.0);
    canvas.save();
    // only inside the opening of the bowl
    canvas.clipPath(Path()..addOval(Rect.fromCenter(center: Offset(s * .5, s * .318), width: s * .845, height: s * .325)));
    final full = (n / 5).clamp(0.0, 1.0), rx = s * (.31 + .07 * full), ry = s * (.088 + .034 * full), c = Offset(s * .5, s * (.398 - .046 * full));
    canvas.translate(c.dx, c.dy);
    canvas.scale(rx, ry);
    // from here on, a round of radius 1
    final m = Curves.easeInOut.transform(mixed), has = things.toSet();
    final base = Color.lerp(
      has.contains('milk')
          ? _white
          : has.contains('flour')
          ? const Color(0xFFFFF6E3)
          : const Color(0xFFFFEFC4),
      batter,
      m,
    )!;
    canvas.drawCircle(const Offset(0, .05), 1, Paint()..color = const Color(0x33203A55));
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-.25, -.4),
          1.5,
          [Color.lerp(base, Colors.white, .35)!, base, Color.lerp(base, const Color(0xFFC98F3A), .35)!],
          [0, .55, 1],
        ),
    );

    // the bands: each colour is pulled around the bowl, faster in the middle, and fades into the batter
    if (mixed > 0 && m < 1) {
      final show = (m * 6).clamp(0.0, 1.0) * (1 - m * m * m);
      for (final (k, color, r0, a0, w) in const [
        ('egg', _yolk, .46, .5, .15),
        ('egg', _yolk, .5, 1.55, .13),
        ('butter', _butter, .62, -.75, .12),
        ('flour', _flour, .4, -2.7, .2),
        ('milk', Color(0xFFFFFFFF), .78, 2.6, .12),
        ('egg', Color(0xFFFFC04A), .74, 3.6, .1),
        ('butter', Color(0xFFFFE58A), .28, 1.2, .12),
      ]) {
        if (!has.contains(k)) continue;
        for (var i = 0; i < 3; i++) {
          final rad = r0 + (i - 1) * .13 * (.4 + m), a = a0 + turned * (1.5 - rad), sweep = .5 + 3.6 * m;
          if (rad < .05) continue;
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: rad),
            a - sweep,
            sweep,
            false,
            Paint()
              ..color = Color.lerp(color, batter, m * .75)!.withValues(alpha: show * (i == 1 ? 1 : .75))
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = w * (1 - .55 * m) * (i == 1 ? 1 : .6),
          );
        }
      }
    }

    // the things themselves, as long as they have not come apart
    final whole = (1 - m * 3.2).clamp(0.0, 1.0);
    if (whole > 0) {
      final count = <String, int>{};
      for (final (i, k) in things.indexed) {
        final j = count[k] = (count[k] ?? -1) + 1;
        if (k == 'milk') continue;
        final p0 = _at[k]![j % _at[k]!.length], a = p0.direction + turned * (1.5 - p0.distance), p = Offset.fromDirection(a, p0.distance);
        final grow = (i == things.length - 1 ? pop : 1.0) * (.55 + .45 * whole);
        canvas.save();
        canvas.translate(p.dx, p.dy);
        // round again, whatever the shape of the opening; what lies deeper is a little flat
        canvas.scale(1 / rx, 1 / ry);
        final u = s * .1 * grow;
        switch (k) {
          case 'egg':
            _egg(canvas, u, whole);
          case 'flour':
            _heap(canvas, u * 1.65, whole);
          case 'butter':
            _cubes(canvas, u, whole);
        }
        canvas.restore();
      }
    }

    // smooth batter: the whisk leaves one soft line from the middle outwards
    if (m > .35) {
      final way = Path();
      for (var i = 0; i <= 90; i++) {
        final p = Offset.fromDirection(turned + i / 90 * 2 * pi * 2.6, .06 + .8 * i / 90);
        i == 0 ? way.moveTo(p.dx, p.dy) : way.lineTo(p.dx, p.dy);
      }
      Paint line(Color c, double w) => Paint()
        ..color = c.withValues(alpha: (m - .35) * .9)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w;
      canvas.drawPath(way.shift(const Offset(.01, .05)), line(const Color(0xFFDFB055), .055));
      canvas.drawPath(way, line(const Color(0xFFFFEDBE), .05));
    }
    canvas.restore();
  }

  void _egg(Canvas c, double u, double a) {
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: u * 2.5, height: u * 1.15), Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: .85 * a));
    c.drawOval(
      Rect.fromCenter(center: Offset(u * .1, u * .08), width: u * 2.1, height: u * .9),
      Paint()..color = const Color(0xFFF3EAD2).withValues(alpha: .6 * a),
    );
    final yolk = Rect.fromCenter(center: Offset(0, -u * .1), width: u * 1.25, height: u * .92);
    c.drawOval(yolk.shift(Offset(0, u * .1)), Paint()..color = const Color(0xFFD97A00).withValues(alpha: .5 * a));
    c.drawOval(
      yolk,
      Paint()
        ..shader = ui.Gradient.radial(
          yolk.center - Offset(u * .2, u * .18),
          u * .8,
          [const Color(0xFFFFD257).withValues(alpha: a), _yolk.withValues(alpha: a), const Color(0xFFF08A0C).withValues(alpha: a)],
          [0, .55, 1],
        ),
    );
    c.drawOval(
      Rect.fromCenter(center: yolk.center - Offset(u * .22, u * .2), width: u * .32, height: u * .17),
      Paint()..color = Colors.white.withValues(alpha: .85 * a),
    );
  }

  void _heap(Canvas c, double u, double a) {
    final p = Path()
      ..moveTo(-u * 1.15, u * .3)
      ..quadraticBezierTo(-u * .75, u * .05, -u * .5, -u * .3)
      ..quadraticBezierTo(-u * .2, -u * .72, u * .08, -u * .66)
      ..quadraticBezierTo(u * .38, -u * .6, u * .6, -u * .2)
      ..quadraticBezierTo(u * .85, u * .12, u * 1.15, u * .3)
      ..quadraticBezierTo(0, u * .66, -u * 1.15, u * .3)
      ..close();
    c.drawPath(p.shift(Offset(0, u * .06)), Paint()..color = const Color(0xFFB99B6B).withValues(alpha: .35 * a));
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(Offset(-u * .5, -u * .6), Offset(u * .8, u * .5), [
          Colors.white.withValues(alpha: a),
          const Color(0xFFE7D9BE).withValues(alpha: a),
        ]),
    );
    final dot = Paint()..color = const Color(0xFFD9C7A2).withValues(alpha: .8 * a);
    for (final (x, y) in const [(-.3, -.1), (.1, -.35), (.35, .05), (-.6, .2), (.05, .15), (.7, .25)]) {
      c.drawCircle(Offset(u * x, u * y), u * .045, dot);
    }
  }

  void _cubes(Canvas c, double u, double a) {
    for (final (x, y) in const [(-.75, .1), (.55, .2), (-.05, -.3)]) {
      final o = Offset(u * x, u * y), w = u * .5, h = u * .24;
      final top = Path()..addPolygon([o + Offset(0, -h), o + Offset(w, 0), o + Offset(0, h), o + Offset(-w, 0)], true);
      final left = Path()..addPolygon([o + Offset(-w, 0), o + Offset(0, h), o + Offset(0, h + w * .7), o + Offset(-w, w * .7)], true);
      final right = Path()..addPolygon([o + Offset(w, 0), o + Offset(0, h), o + Offset(0, h + w * .7), o + Offset(w, w * .7)], true);
      c.drawPath(left, Paint()..color = const Color(0xFFF2B62A).withValues(alpha: a));
      c.drawPath(right, Paint()..color = const Color(0xFFFFC93C).withValues(alpha: a));
      c.drawPath(top, Paint()..color = const Color(0xFFFFE98F).withValues(alpha: a));
    }
  }

  @override
  bool shouldRepaint(BowlPainter old) => old.pop != pop || old.mixed != mixed || old.turned != turned || old.things.length != things.length;
}

/// The batter around the wires of the whisk.
class _DipPainter extends CustomPainter {
  const _DipPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size z) {
    final o = Offset.zero & z;
    canvas.drawOval(o, Paint()..color = Color.lerp(color, const Color(0xFFC98F3A), .22)!);
    canvas.drawOval(o.deflate(z.height * .12).shift(Offset(0, z.height * .1)), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DipPainter old) => old.color != color;
}

/// Small coloured sugar pieces scattered on the cake. The last handful is still falling while [fall] goes to 1.
class SprinklePainter extends CustomPainter {
  SprinklePainter(List<Sprinkle> sugar, this.batch, this.fall) : sugar = [...sugar];
  final List<Sprinkle> sugar;
  final int batch;
  final double fall;
  static const colors = [Color(0xFFFF4F86), Color(0xFFFFC21A), Color(0xFF2FC2DE), Color(0xFF9B5DE5), Color(0xFFFFFFFF), Color(0xFF55C56A)];
  @override
  void paint(Canvas canvas, Size z) {
    final s = z.width, l = s * .036, w = s * .0135;
    for (final x in sugar) {
      final up = x.batch == batch ? (1 - fall) * s * (.2 + .012 * (x.color + x.turn)) : 0.0;
      // on the top they lie flat, so they are seen shorter from front to back
      canvas.save();
      canvas.translate(x.at.dx * s, x.at.dy * s - up);
      canvas.scale(1, .8);
      canvas.rotate(x.turn);
      final bar = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: l, height: w), Radius.circular(w / 2));
      if (up == 0) canvas.drawRRect(bar.shift(Offset.fromDirection(-x.turn + pi / 2, w * .45)), Paint()..color = const Color(0x66552200));
      canvas.drawRRect(bar, Paint()..color = colors[x.color]);
      canvas.drawLine(
        Offset(-l * .28, -w * .18),
        Offset(l * .1, -w * .18),
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..strokeWidth = w * .24
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(SprinklePainter old) => old.fall != fall || old.sugar.length != sugar.length || old.batch != batch;
}
