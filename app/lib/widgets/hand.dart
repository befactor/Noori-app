import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The pointing hand of ../public/img/r/ui-tap.svg, drawn from the same lines. Its finger tip is at (.45, .08).
class Hand extends StatelessWidget {
  const Hand({super.key, this.size = 62});
  final double size;
  static const tip = Offset(.45, .08);
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const _HandPainter());
}

class _HandPainter extends CustomPainter {
  const _HandPainter();
  @override
  void paint(Canvas canvas, Size z) {
    canvas.scale(z.width / 64);
    final p = Path()..moveTo(24, 36);
    void arc(double r, double x, double y) => p.relativeArcToPoint(Offset(x, y), radius: Radius.circular(r));
    p.lineTo(24, 10);
    arc(5, 10, 0);
    p.relativeLineTo(0, 17);
    arc(5, 9, 2);
    arc(5, 8, 3);
    arc(4.5, 7, 4);
    p
      ..relativeLineTo(0, 10)
      ..relativeCubicTo(0, 9, -7, 15, -16, 15)
      ..relativeLineTo(-5, 0)
      ..relativeCubicTo(-6, 0, -9, -3, -12, -8)
      ..relativeLineTo(-12, -12)
      ..relativeCubicTo(-3, -4, 2, -9, 6, -6)
      ..close();
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawShadow(p, Colors.black, 3, false);
    canvas.drawPath(p, line(Colors.white, 7));
    canvas.drawPath(p, Paint()..color = const Color(0xFFFFCB9A));
    final edge = line(const Color(0xFF9A5A2C), 2.6);
    canvas.drawPath(p, edge);
    for (final (x, y, h) in const [(34.0, 27.0, 8.0), (43.0, 30.0, 6.0), (51.0, 33.0, 5.0)]) {
      canvas.drawLine(Offset(x, y), Offset(x, y + h), edge);
    }
  }

  @override
  bool shouldRepaint(_HandPainter old) => false;
}

/// Shows the next move over and over: the hand presses at [from] and pulls to [to], or taps where there is no [to].
class HandGuide extends StatefulWidget {
  const HandGuide({super.key, required this.from, this.to});
  final Offset from;
  final Offset? to;
  @override
  State<HandGuide> createState() => _HandGuideState();
}

class _HandGuideState extends State<HandGuide> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.to == null ? 1000 : 2100),
  )..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const s = 62.0;
    return Positioned(
      left: widget.from.dx - s * Hand.tip.dx,
      top: widget.from.dy - s * Hand.tip.dy,
      width: s,
      height: s,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _c,
            child: const Hand(size: s),
            builder: (_, c) {
              final v = _c.value;
              if (widget.to == null) {
                return Transform.translate(
                  offset: Offset(0, 10 * sin(v * pi)),
                  child: Transform.scale(scale: 1 - .1 * sin(v * pi), child: c),
                );
              }
              final go = Curves.easeInOut.transform(((v - .22) / .52).clamp(0, 1)), show = v < .12 ? v / .12 : ((1 - v) / .12).clamp(0.0, 1.0);
              return Opacity(
                opacity: show,
                child: Transform.translate(
                  offset: (widget.to! - widget.from) * go,
                  child: Transform.scale(scale: v > .16 && v < .82 ? .88 : 1, child: c),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A hand that taps on [child] after a while: the one thing to press now.
class TapHint extends StatefulWidget {
  const TapHint({super.key, required this.child, this.on = true, this.after = const Duration(milliseconds: 2600)});
  final Widget child;
  final bool on;
  final Duration after;
  @override
  State<TapHint> createState() => _TapHintState();
}

class _TapHintState extends State<TapHint> {
  Timer? _t;
  bool _show = false;
  void _wait() {
    _t?.cancel();
    if (widget.on) {
      _t = Timer(widget.after, () {
        if (mounted) setState(() => _show = true);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _wait();
  }

  @override
  void didUpdateWidget(TapHint old) {
    super.didUpdateWidget(old);
    if (old.on == widget.on) return;
    _show = false;
    _wait();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      widget.child,
      if (_show && widget.on)
        Positioned.fill(
          child: LayoutBuilder(
            builder: (_, c) => Stack(
              clipBehavior: Clip.none,
              children: [HandGuide(from: Offset(c.maxWidth / 2, c.maxHeight * .5))],
            ),
          ),
        ),
    ],
  );
}

/// Small things that fly from the finger: bubbles, soil, seeds, drops, crumbs, stars.
enum Bit { bubble, soil, seed, drop, crumb, star, flour, steam }

class Bits extends StatefulWidget {
  const Bits({super.key});
  @override
  State<Bits> createState() => BitsState();
}

class _B {
  _B(this.kind, this.at, this.v, this.size, this.life, this.color, this.turn);
  final Bit kind;
  Offset at, v;
  final double size, life, turn;
  final Color color;
  double age = 0;
}

class BitsState extends State<Bits> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(days: 1))..addListener(_step);
  final _list = <_B>[], _r = Random(5);
  Duration _last = Duration.zero;

  void burst(Offset at, Bit kind, int n, {double spread = 34}) {
    if (!mounted || _list.length > 220) return;
    for (var i = 0; i < n; i++) {
      double u(double a, double b) => a + _r.nextDouble() * (b - a);
      final p = at + Offset(u(-spread, spread), u(-spread, spread) * .6);
      _list.add(switch (kind) {
        Bit.bubble => _B(kind, p, Offset(u(-18, 18), u(-90, -30)), u(4, 13), u(.7, 1.4), Colors.white, 0),
        Bit.soil => _B(
          kind,
          p,
          Offset(u(-90, 90), u(-190, -60)),
          u(3, 7),
          u(.45, .75),
          const [Color(0xFF6A3A1B), Color(0xFF85502B), Color(0xFF4E2911)][i % 3],
          u(-6, 6),
        ),
        Bit.seed => _B(kind, p, Offset(u(-16, 16), u(60, 160)), u(3.5, 5.5), u(.3, .5), const Color(0xFFE8B565), u(-4, 4)),
        Bit.drop => _B(kind, p, Offset(u(-24, 6), u(120, 260)), u(3, 6), u(.35, .6), const Color(0xFF6EC6F5), 0),
        Bit.crumb => _B(kind, p, Offset(u(-60, 60), u(-90, 0)), u(2, 4.5), u(.4, .8), const [Color(0xFFE9BD67), Color(0xFFC98A3F)][i % 2], u(-6, 6)),
        Bit.star => _B(
          kind,
          at,
          Offset.fromDirection(i * 2 * pi / n + u(-.2, .2), u(70, 170)),
          u(6, 11),
          u(.6, .95),
          const [Color(0xFFFFC23D), Color(0xFFFFE27A), Color(0xFFFF9CC2)][i % 3],
          u(-5, 5),
        ),
        Bit.flour => _B(kind, p, Offset(u(-60, 60), u(-70, 10)), u(6, 16), u(.5, .9), const Color(0xFFFFFFFF), 0),
        Bit.steam => _B(kind, p, Offset(u(-10, 10), u(-60, -30)), u(7, 14), u(.9, 1.5), const Color(0xFFFFFFFF), 0),
      });
    }
    if (!_c.isAnimating) {
      _last = Duration.zero;
      _c.forward(from: 0);
    }
  }

  void _step() {
    final now = _c.lastElapsedDuration ?? Duration.zero, dt = min(.05, max(0.0, (now - _last).inMicroseconds / 1e6));
    _last = now;
    for (final b in _list) {
      b.age += dt;
      if (b.kind == Bit.soil || b.kind == Bit.crumb || b.kind == Bit.star) b.v += Offset(0, 420 * dt);
      b.at += b.v * dt;
    }
    _list.removeWhere((b) => b.age >= b.life);
    if (_list.isEmpty) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(size: Size.infinite, painter: _BitsPainter(_list, _c)),
  );
}

class _BitsPainter extends CustomPainter {
  _BitsPainter(this.list, Listenable tick) : super(repaint: tick);
  final List<_B> list;
  @override
  void paint(Canvas canvas, Size z) {
    for (final b in list) {
      final k = b.age / b.life, a = k < .7 ? 1.0 : (1 - k) / .3, p = Paint()..color = b.color.withValues(alpha: a);
      canvas.save();
      canvas.translate(b.at.dx, b.at.dy);
      if (b.turn != 0) canvas.rotate(b.turn * b.age);
      switch (b.kind) {
        case Bit.bubble:
          canvas.drawCircle(Offset.zero, b.size, Paint()..color = const Color(0xFFD8F3FF).withValues(alpha: .55 * a));
          canvas.drawCircle(
            Offset.zero,
            b.size,
            Paint()
              ..color = Colors.white.withValues(alpha: .9 * a)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
          canvas.drawCircle(Offset(-b.size * .35, -b.size * .35), b.size * .22, p);
        case Bit.drop:
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: b.size, height: b.size * 2), p);
        case Bit.seed:
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: b.size, height: b.size * 1.6), p);
        case Bit.star:
          canvas.drawPath(starShape(b.size), p);
        case Bit.flour || Bit.steam:
          canvas.drawCircle(Offset.zero, b.size * (1 + k), Paint()..color = b.color.withValues(alpha: .45 * a));
        case Bit.soil || Bit.crumb:
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: b.size * 1.6, height: b.size * 1.3), Radius.circular(b.size * .5)),
            p,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BitsPainter old) => true;
}

/// A star with five points around the origin.
Path starShape(double r) => Path()..addPolygon([for (var i = 0; i < 10; i++) Offset.fromDirection(-pi / 2 + i * pi / 5, i.isEven ? r : r * .48)], true);

/// The colours of a happy place that is lit up while something is held over it.
const glow = [BoxShadow(color: Color(0xFFFFC23D), spreadRadius: 4), BoxShadow(color: Color(0xAAFFE27A), spreadRadius: 6, blurRadius: 22)];

/// The edge of what comes next.
const nextEdge = Color(0xFFF2A41F), nextFill = Color(0xFFFFF0C4), doneFill = Color(0xFFDFF7E4);
