import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/play.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'play.dart';
import 'room_play.dart' show hueShift;

/// Balloons, football, basketball and the run: the teacher asks for what the child chose to learn.
abstract class QuizState<T extends StatefulWidget> extends GameState<T> {
  @override
  String get place => 'sc-sky';
  QuizAsk? _q;
  QuizAsk get q => _q!;
  late final _names = app.content.sara.keys.toList().sublist(39, 67);

  @override
  void start() => _q = QuizAsk.make(level, r, topic: app.store.topic ?? 'mix', choices: choices, not: _q);
  int get choices => 3;

  @override
  List<String> get call => [
    switch (q.kind) {
      Quiz.letter => 'أين حرف ${_names[q.answer]}',
      Quiz.english => 'أين الحرف الإنجليزي ${label(q.answer)}',
      Quiz.number => 'أين الرقم ${digitNames[q.answer]}',
      Quiz.color => 'أين اللون ${quizColors[q.answer].$2}',
      Quiz.shape => 'أين شكل ${quizShapes[q.answer].$1}',
    },
  ];

  String get question => app.t('${call.first}؟', switch (q.kind) {
    Quiz.letter || Quiz.english => 'Where is the letter ${label(q.answer)}?',
    Quiz.number => 'Where is the number ${q.answer}?',
    Quiz.color => 'Where is ${quizColors[q.answer].$3}?',
    Quiz.shape => 'Where is the ${quizShapes[q.answer].$2}?',
  });

  String label(int i) => switch (q.kind) {
    Quiz.letter => arabicLetters[i],
    Quiz.english => String.fromCharCode(65 + i),
    Quiz.number => app.store.num(i),
    Quiz.color => app.t(quizColors[i].$2, quizColors[i].$3),
    Quiz.shape => app.t(quizShapes[i].$1, quizShapes[i].$2),
  };

  /// The choice itself, to be put on a sign, a ball or a bubble.
  Widget choice(int i) => switch (q.kind) {
    Quiz.letter || Quiz.english || Quiz.number => FittedBox(child: Text(label(i), style: disp(60, h: 1.25))),
    Quiz.color => FractionallySizedBox(
      widthFactor: .78,
      heightFactor: .78,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-.4, -.5),
            colors: [Color.lerp(Color(quizColors[i].$1), Colors.white, .45)!, Color(quizColors[i].$1)],
          ),
        ),
      ),
    ),
    Quiz.shape => CustomPaint(painter: ShapePainter(i), size: Size.infinite),
  };

  Widget banner(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Container(
      height: isShort(context) ? 46 : 58,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: app.world.acc, width: 4),
      ),
      child: FittedBox(child: Text(question, style: disp(28, h: 1.3))),
    ),
  );

  Widget scene(Widget Function(Size) build) => Expanded(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: LayoutBuilder(builder: (_, c) => build(c.biggest)),
    ),
  );
}

Path starPath(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final a = -pi / 2 + i * pi / 5, d = i.isEven ? r : r * .5;
    final o = c + Offset(cos(a), sin(a)) * d;
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

/// Soft round shapes with a light from above, like the other pictures of the app.
class ShapePainter extends CustomPainter {
  const ShapePainter(this.shape);
  final int shape;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.shortestSide * .36;
    final path = switch (shape) {
      0 => Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      1 => Path()..addRect(Rect.fromCircle(center: c, radius: r * .82)),
      2 =>
        Path()
          ..moveTo(c.dx, c.dy - r * .9)
          ..lineTo(c.dx + r, c.dy + r * .8)
          ..lineTo(c.dx - r, c.dy + r * .8)
          ..close(),
      3 => starPath(c, r * 1.05),
      4 =>
        Path()
          ..moveTo(c.dx, c.dy + r * .95)
          ..cubicTo(c.dx - r * 1.9, c.dy - r * .3, c.dx - r * .7, c.dy - r * 1.5, c.dx, c.dy - r * .4)
          ..cubicTo(c.dx + r * .7, c.dy - r * 1.5, c.dx + r * 1.9, c.dy - r * .3, c.dx, c.dy + r * .95)
          ..close(),
      _ => Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: r)),
        Path()..addOval(Rect.fromCircle(center: c + Offset(r * .5, -r * .12), radius: r * .82)),
      ),
    };
    final color = Color(quizColors[const [2, 3, 5, 1, 0, 4][shape]].$1);
    canvas.drawPath(path.shift(Offset(0, r * .12)), Paint()..color = Color.lerp(color, ink, .35)!);
    for (final style in PaintingStyle.values) {
      canvas.drawPath(
        path,
        Paint()
          ..style = style
          ..strokeWidth = r * .16
          ..strokeJoin = StrokeJoin.round
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(color, Colors.white, .4)!, color],
          ).createShader(Rect.fromCircle(center: c, radius: r * 1.1)),
      );
    }
  }

  @override
  bool shouldRepaint(ShapePainter old) => old.shape != shape;
}

/// The colours of the questions; the yellow is a little lighter, so that nobody takes it for the orange.
Color balloonTint(int i) => i == 1 ? const Color(0xFFFFE03A) : Color(quizColors[i].$1);

/// Paints the red balloon in one exact colour: its middle tone becomes [c], its shine stays white and its shade darker.
ColorFilter balloonColor(Color c) {
  const mid = .56;
  List<double> row(double v) {
    final a = (1 - v) / (1 - mid) * .8;
    return [.299 * a, .587 * a, .114 * a, 0, (v - a * mid) * 255];
  }

  return ColorFilter.matrix([...row(c.r), ...row(c.g), ...row(c.b), 0, 0, 0, 1, 0]);
}

/// A round white sign with a coloured edge that carries a choice.
class Sign extends StatelessWidget {
  const Sign({super.key, required this.child, this.edge = const Color(0xFFFFCA48), this.pad = .13});
  final Widget child;
  final Color edge;
  final double pad;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) => Container(
      alignment: Alignment.center,
      padding: EdgeInsets.all(c.biggest.shortestSide * pad),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: edge, width: max(3, c.biggest.shortestSide * .07)),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .25), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: child,
    ),
  );
}

/// The friends who watch the match; they jump when it goes well.
class Fans extends StatelessWidget {
  const Fans({super.key, required this.happy, required this.width, required this.size, this.count = 7});
  final bool happy;
  final double width, size;
  final int count;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: size * 1.3,
    child: Stack(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedPositioned(
            duration: Duration(milliseconds: 260 + 60 * (i % 3)),
            curve: happy ? Curves.easeOutBack : Curves.bounceOut,
            left: (width - size) / (count - 1) * i,
            top: happy ? 0 : size * (i.isEven ? .24 : .32),
            width: size,
            height: size,
            child: Image.asset(img(i.isEven ? 'g/cat' : 'g/panda')),
          ),
      ],
    ),
  );
}

Offset _curve(Offset a, Offset b, Offset c, double t) => Offset.lerp(Offset.lerp(a, b, t), Offset.lerp(b, c, t), t)!;

// ---------------------------------------------------------------- letter balloons

class BalloonsScreen extends StatefulWidget {
  const BalloonsScreen({super.key});
  @override
  State<BalloonsScreen> createState() => _BalloonsState();
}

class _BalloonsState extends QuizState<BalloonsScreen> with SingleTickerProviderStateMixin {
  int _popped = -1, _miss = -1;
  late final _rise = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (levels['sky']![level] * 1000).round()),
  )..repeat();

  @override
  (String, String) get title => ('بالونات التعلم', 'Learning balloons');
  @override
  int get rounds => rule('bal', level);
  @override
  int get choices => 1 + rule('balN', level);

  @override
  void start() {
    super.start();
    _popped = _miss = -1;
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  static const _hues = [0.0, 145.0, 224.0, 67.0];

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      banner(context),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(image: AssetImage(img('g/sky')), fit: BoxFit.cover),
            ),
            child: LayoutBuilder(
              builder: (_, c) {
                final n = q.options.length, w = min(c.maxWidth / max(3, n) * .96, c.maxHeight * .36), h = w * 1.21;
                return AnimatedBuilder(
                  animation: _rise,
                  builder: (_, _) => Stack(
                    children: [
                      for (final (i, x) in q.options.indexed)
                        () {
                          // each balloon rises in its own lane; all of them can be reached from the start
                          final v = (_rise.value + const [.42, .12, .55, .25][i % 4]) % 1;
                          return Positioned(
                            left: c.maxWidth / n * (i + .5) - w / 2 + sin(v * 6 * pi) * w * .04,
                            top: c.maxHeight - v * (c.maxHeight + h),
                            width: w,
                            height: h,
                            child: Shake(times: x == _miss ? wrongs : 0, child: _balloon(app, x, _hues[(i + score) % 4])),
                          );
                        }(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ],
  );

  Widget _balloon(App app, int x, double hue) => Press(
    label: label(x),
    fx: Fx.tap,
    onTap: () {
      if (x != q.answer) {
        _miss = x;
        return wrong();
      }
      app.sound.fx(Fx.pop);
      setState(() => _popped = x);
      right(next: start);
    },
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: x == _popped ? 0 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: x == _popped ? 1.7 : 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              // asked for a colour, the balloon itself has it
              colorFilter: q.kind == Quiz.color ? balloonColor(balloonTint(x)) : hueShift(hue),
              child: Image.asset(img('g/balloon'), fit: BoxFit.fill),
            ),
            if (q.kind != Quiz.color)
              Align(
                alignment: const Alignment(0, -.35),
                child: FractionallySizedBox(
                  heightFactor: .6,
                  child: q.kind.index < 3
                      ? FittedBox(
                          child: Text(
                            label(x),
                            style: disp(60, color: Colors.white, h: 1.3).copyWith(
                              shadows: [Shadow(color: ink.withValues(alpha: .45), blurRadius: 6, offset: const Offset(0, 2))],
                            ),
                          ),
                        )
                      : AspectRatio(
                          aspectRatio: 1,
                          child: Sign(edge: Colors.white, pad: .04, child: choice(x)),
                        ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- football

class FootballScreen extends StatefulWidget {
  const FootballScreen({super.key});
  @override
  State<FootballScreen> createState() => _FootballState();
}

class _FootballState extends QuizState<FootballScreen> with TickerProviderStateMixin {
  late final _fly = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late final _sway = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
  int _at = -1;
  bool _in = false, _back = false;
  Offset _drag = Offset.zero;

  @override
  (String, String) get title => ('هدف التعلم', 'Learning goal');

  @override
  void start() {
    super.start();
    _at = -1;
    _in = _back = false;
    _fly.value = 0;
  }

  @override
  void dispose() {
    _fly.dispose();
    _sway.dispose();
    super.dispose();
  }

  void _shoot(int i) {
    if (wait || _fly.isAnimating) return;
    app.sound.fx(Fx.knock);
    setState(() {
      _at = i;
      wait = true;
      _back = false;
    });
    _fly.duration = const Duration(milliseconds: 620);
    _fly.forward(from: 0);
    later(640, () {
      if (q.options[i] == q.answer) {
        _in = true;
        return right(next: start, pause: 1300);
      }
      wrong();
      setState(() => _back = true);
      _fly.duration = const Duration(milliseconds: 460);
      _fly.reverse(from: 1);
      later(480, () => setState(() => wait = false));
    });
  }

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      banner(context),
      scene((z) {
        final w = z.width,
            h = z.height,
            gw = min(w * .92, h * .95),
            gh = min(gw * .56, h * .42),
            left = (w - gw) / 2,
            top = h * .17,
            sign = min(gw * .27, gh * .62);
        final ball = min(w * .24, h * .17), home = Offset(w / 2, h * .85), keeper = gh * .47;
        Offset target(int i) => Offset(left + gw * (.2 + .3 * i), top + gh * .42);
        return GestureDetector(
          onPanStart: (_) => _drag = Offset.zero,
          onPanUpdate: (d) => _drag += d.delta,
          onPanEnd: (_) {
            if (_drag.dy > -20) return;
            // the sign that lies closest to where the finger was going
            final x = home.dx + _drag.dx / -_drag.dy * (home.dy - target(0).dy);
            _shoot(((x - left) / gw * 3).floor().clamp(0, 2));
          },
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _Pitch(Rect.fromLTWH(left, top, gw, gh), _in))),
              Positioned(
                left: 0,
                top: max(0, top - h * .115),
                child: Fans(happy: _in, width: w, size: h * .1),
              ),
              Positioned.fill(child: CustomPaint(painter: _Net(Rect.fromLTWH(left, top, gw, gh)))),
              for (final (i, o) in q.options.indexed)
                Positioned.fromRect(
                  rect: Rect.fromCircle(center: target(i), radius: sign / 2),
                  child: Shake(
                    times: i == _at && _back ? wrongs : 0,
                    child: AnimatedScale(
                      scale: _in && i == _at ? 1.18 : 1,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.elasticOut,
                      child: Press(
                        label: label(o),
                        onTap: () => _shoot(i),
                        child: Sign(edge: _in && i == _at ? good : const Color(0xFFFFCA48), child: choice(o)),
                      ),
                    ),
                  ),
                ),
              // the panda keeps the goal, and catches only the wrong shots
              AnimatedBuilder(
                animation: _sway,
                builder: (_, c) {
                  final x = _at >= 0 && !_in && _fly.value > 0 ? target(_at).dx : w / 2 + (Curves.easeInOut.transform(_sway.value) - .5) * gw * .5;
                  return AnimatedPositioned(
                    duration: Duration(milliseconds: _at >= 0 && !_in ? 380 : 60),
                    left: x - keeper / 2,
                    top: top + gh - keeper * (_at >= 0 && !_in && _fly.value > .2 ? 1.25 : .84),
                    width: keeper,
                    height: keeper,
                    child: c!,
                  );
                },
                child: Image.asset(img('g/panda')),
              ),
              AnimatedBuilder(
                animation: _fly,
                builder: (_, c) {
                  final v = _fly.value, to = _at < 0 ? home : target(_at), mid = Offset((home.dx + to.dx) / 2, min(home.dy, to.dy) - h * .1);
                  final p = _curve(home, mid, to, _back ? v : Curves.easeOut.transform(v)), s = ball * (1 - .42 * v);
                  return Positioned(
                    left: p.dx - s / 2,
                    top: p.dy - s / 2,
                    width: s,
                    height: s,
                    child: IgnorePointer(
                      child: Transform.rotate(angle: v * 7, child: c),
                    ),
                  );
                },
                child: Image.asset(img('r/hb-ball')),
              ),
              if (_at < 0 && score == 0)
                Positioned(
                  left: home.dx - 26,
                  top: home.dy - ball * .1,
                  width: 60,
                  height: 60,
                  child: IgnorePointer(child: Floaty(amount: 16, child: Image.asset(img('r/ui-hand')))),
                ),
            ],
          ),
        );
      }),
    ],
  );
}

class _Pitch extends CustomPainter {
  const _Pitch(this.goal, this.happy);
  final Rect goal;
  final bool happy;
  @override
  void paint(Canvas canvas, Size z) {
    final all = Offset.zero & z, line = goal.bottom - goal.height * .06;
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7FD4FF), Color(0xFFE3F8FF)],
          stops: [0, .5],
        ).createShader(all),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(-20, goal.top - z.height * .02, z.width + 20, line), const Radius.circular(18)),
      Paint()..color = const Color(0xFF4FA9DE),
    );
    // grass in stripes that get wider towards the child
    var y = line, h = z.height * .05, i = 0;
    while (y < z.height) {
      canvas.drawRect(Rect.fromLTWH(0, y, z.width, h + 1), Paint()..color = i++ % 2 == 0 ? const Color(0xFF6FD06B) : const Color(0xFF5CC25F));
      y += h;
      h *= 1.35;
    }
    final white = Paint()
      ..color = Colors.white.withValues(alpha: .85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawPath(
      Path()
        ..moveTo(goal.left + goal.width * .06, line + 4)
        ..lineTo(goal.left - goal.width * .02, line + z.height * .15)
        ..lineTo(goal.right + goal.width * .02, line + z.height * .15)
        ..lineTo(goal.right - goal.width * .06, line + 4),
      white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(z.width / 2, z.height * .925), width: z.width * .3, height: z.height * .05),
      Paint()..color = const Color(0x33143B2A),
    );
  }

  @override
  bool shouldRepaint(_Pitch old) => old.goal != goal || old.happy != happy;
}

class _Net extends CustomPainter {
  const _Net(this.goal);
  final Rect goal;
  @override
  void paint(Canvas canvas, Size z) {
    final t = goal.width * .045, inside = goal.deflate(t);
    canvas.drawRect(inside, Paint()..color = const Color(0x2214324A));
    final net = Paint()
      ..color = const Color(0xFFFFF6E3)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipRect(inside);
    final step = goal.width / 11;
    for (var x = inside.left - goal.height; x < inside.right + goal.height; x += step) {
      canvas.drawLine(Offset(x, inside.top), Offset(x + goal.height, inside.bottom), net);
      canvas.drawLine(Offset(x, inside.top), Offset(x - goal.height, inside.bottom), net);
    }
    canvas.restore();
    final post = Path()
      ..moveTo(goal.left + t / 2, goal.bottom)
      ..lineTo(goal.left + t / 2, goal.top + t)
      ..quadraticBezierTo(goal.left + t / 2, goal.top + t / 2, goal.left + t, goal.top + t / 2)
      ..lineTo(goal.right - t, goal.top + t / 2)
      ..quadraticBezierTo(goal.right - t / 2, goal.top + t / 2, goal.right - t / 2, goal.top + t)
      ..lineTo(goal.right - t / 2, goal.bottom);
    for (final (c, w, d) in [(const Color(0xFF0B7F79), t, 3.0), (const Color(0xFF25BDB1), t, 0.0), (const Color(0x77FFFFFF), t * .28, -t * .18)]) {
      canvas.drawPath(
        post.shift(Offset(0, d)),
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_Net old) => old.goal != goal;
}

// ---------------------------------------------------------------- basketball

class BasketScreen extends StatefulWidget {
  const BasketScreen({super.key});
  @override
  State<BasketScreen> createState() => _BasketState();
}

class _BasketState extends QuizState<BasketScreen> with SingleTickerProviderStateMixin {
  late final _fly = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  int _at = -1;
  bool _hit = false;

  @override
  (String, String) get title => ('سلة التعلم', 'Learning hoop');

  @override
  void start() {
    super.start();
    _at = -1;
    _hit = false;
    _fly.value = 0;
  }

  @override
  void dispose() {
    _fly.dispose();
    super.dispose();
  }

  void _throw(int i) {
    if (wait) return;
    final ok = q.options[i] == q.answer;
    app.sound.fx(Fx.knock);
    setState(() {
      _at = i;
      wait = true;
    });
    _fly.forward(from: 0);
    later(620, () {
      if (!ok) return wrong();
      app.sound.fx(Fx.splash);
      setState(() => _hit = true);
    });
    later(1020, () {
      if (ok) return right(next: start, pause: 1000);
      setState(() {
        wait = false;
        _at = -1;
      });
      _fly.value = 0;
    });
  }

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      banner(context),
      scene((z) {
        final w = z.width, h = z.height, ball = min(w * .29, h * .23), hoop = min(w * .66, h * .5), rim = Offset(w / 2, h * .06 + hoop * .62);
        Offset home(int i) => Offset(w * (.18 + .32 * i), h - ball * .66);
        Widget one(int i) => AnimatedBuilder(
          animation: _fly,
          builder: (_, c) {
            final v = i == _at ? _fly.value : 0.0, from = home(i), right = q.options[i] == q.answer;
            var p = from, s = 1.0;
            if (v > 0) {
              // up in an arc to the ring, then down through the net, or off the ring and back
              const up = .6;
              final above = rim - Offset(0, hoop * .16);
              if (v < up) {
                p = _curve(from, Offset((from.dx + rim.dx) / 2, -h * .12), above, Curves.easeOut.transform(v / up));
                s = 1 - .42 * v / up;
              } else {
                final k = (v - up) / (1 - up);
                p = right
                    ? above + Offset(0, hoop * .52 * k * k)
                    : _curve(above, Offset((above.dx + from.dx) / 2 + (i == 1 ? hoop * .5 : 0), above.dy - h * .12), from, k);
                s = right ? .58 : .58 + .42 * k;
              }
            }
            return Positioned(
              left: p.dx - ball * s / 2,
              top: p.dy - ball * s / 2,
              width: ball * s,
              height: ball * s,
              child: Opacity(
                opacity: right && v == 1 ? 0 : 1,
                child: Transform.rotate(angle: v * (i - 1.5) * 2 * (v < 1 ? 1 : 0), child: c),
              ),
            );
          },
          child: Shake(
            times: i == _at ? 0 : 0,
            child: GestureDetector(
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) < -60) _throw(i);
              },
              child: Press(
                label: label(q.options[i]),
                onTap: () => _throw(i),
                child: CustomPaint(
                  painter: const BasketBall(),
                  child: Center(
                    child: FractionallySizedBox(
                      widthFactor: .66,
                      heightFactor: .66,
                      child: Sign(edge: const Color(0xFFFFE3C2), pad: .08, child: choice(q.options[i])),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: const _Court())),
            Positioned(
              left: 0,
              top: h * .6 - h * .11,
              child: Fans(happy: _hit, width: w, size: h * .1, count: 6),
            ),
            Positioned.fill(child: CustomPaint(painter: _Hoop(rim, hoop, false, _hit))),
            for (var i = 0; i < 3; i++)
              if (i != _at) one(i),
            if (_at >= 0) one(_at),
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _Hoop(rim, hoop, true, _hit))),
            ),
          ],
        );
      }),
    ],
  );
}

class BasketBall extends CustomPainter {
  const BasketBall();
  @override
  void paint(Canvas canvas, Size z) {
    final c = z.center(Offset.zero), r = z.shortestSide / 2, box = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.5),
          radius: 1.05,
          colors: [Color(0xFFFFB45C), Color(0xFFF4811F), Color(0xFFC9560D)],
          stops: [0, .55, 1],
        ).createShader(box),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(box));
    final line = Paint()
      ..color = const Color(0xFF6B2E12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .07;
    canvas.drawLine(c - Offset(r, 0), c + Offset(r, 0), line);
    canvas.drawLine(c - Offset(0, r), c + Offset(0, r), line);
    canvas.drawCircle(c - Offset(r * 1.35, 0), r * .95, line);
    canvas.drawCircle(c + Offset(r * 1.35, 0), r * .95, line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BasketBall old) => false;
}

class _Court extends CustomPainter {
  const _Court();
  @override
  void paint(Canvas canvas, Size z) {
    final all = Offset.zero & z, floor = z.height * .6;
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8E7BFF), Color(0xFFFFC7DD)],
          stops: [0, .6],
        ).createShader(all),
    );
    final glow = Paint()..color = Colors.white.withValues(alpha: .16);
    for (final x in [.12, .88]) {
      canvas.drawPath(
        Path()
          ..moveTo(z.width * x, 0)
          ..lineTo(z.width * (.5 + (x - .5) * .1), floor)
          ..lineTo(z.width * (1 - x) * .5 + z.width * .25, floor)
          ..close(),
        glow,
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(0, floor, z.width, z.height),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE9A55C), Color(0xFFFFD08A)],
        ).createShader(Rect.fromLTRB(0, floor, z.width, z.height)),
    );
    final line = Paint()
      ..color = const Color(0x33A35B1E)
      ..strokeWidth = 2;
    for (var i = -8; i <= 8; i++) {
      canvas.drawLine(Offset(z.width / 2 + i * z.width * .07, floor), Offset(z.width / 2 + i * z.width * .19, z.height), line);
    }
    canvas.drawArc(
      Rect.fromCenter(center: Offset(z.width / 2, floor), width: z.width * .9, height: z.height * .3),
      0,
      pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(_Court old) => false;
}

/// The board and the ring. The front half of the ring and the net are drawn over the ball.
class _Hoop extends CustomPainter {
  const _Hoop(this.rim, this.size, this.front, this.hit);
  final Offset rim;
  final double size;
  final bool front, hit;
  @override
  void paint(Canvas canvas, Size z) {
    final rw = size * .46, rh = rw * .26, ring = Rect.fromCenter(center: rim, width: rw, height: rh);
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (!front) {
      final board = RRect.fromRectAndRadius(Rect.fromCenter(center: rim - Offset(0, size * .28), width: size, height: size * .62), Radius.circular(size * .08));
      canvas.drawRect(Rect.fromCenter(center: rim + Offset(0, size * .55), width: size * .07, height: size * 1.1), Paint()..color = const Color(0xFF5B6FA8));
      canvas.drawRRect(board.shift(const Offset(0, 5)), Paint()..color = const Color(0xFF0B7F79));
      canvas.drawRRect(board, Paint()..color = const Color(0xFFFFF8EA));
      canvas.drawRRect(board.deflate(size * .02), stroke(const Color(0xFF25BDB1), size * .05));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: rim - Offset(0, size * .2), width: size * .36, height: size * .28), Radius.circular(size * .03)),
        stroke(const Color(0xFF25BDB1), size * .03),
      );
      canvas.drawArc(ring, pi, pi, false, stroke(const Color(0xFFC93A3A), size * .04));
      return;
    }
    final wide = hit ? 1.16 : 1.0, net = stroke(const Color(0xFFFFF6E3), size * .018), deep = size * .36;
    Offset at(double a, double d) {
      final k = 1 - .42 * d;
      return Offset(rim.dx + cos(a) * rw / 2 * k * (d > .2 ? wide : 1), rim.dy + sin(a) * rh / 2 * k + deep * d);
    }

    for (var i = 0; i <= 6; i++) {
      final a = pi * i / 6;
      for (final dir in [-1, 1]) {
        final p = Path()..moveTo(at(a, 0).dx, at(a, 0).dy);
        for (var d = 1; d <= 4; d++) {
          final o = at((a + dir * d * pi / 12).clamp(0, pi), d / 4);
          p.lineTo(o.dx, o.dy);
        }
        canvas.drawPath(p, net);
      }
    }
    canvas.drawArc(ring, 0, pi, false, stroke(const Color(0xFFC93A3A), size * .055));
    canvas.drawArc(ring.shift(Offset(0, -size * .008)), 0, pi, false, stroke(const Color(0xFFFF6A5E), size * .035));
  }

  @override
  bool shouldRepaint(_Hoop old) => old.hit != hit || old.rim != rim || old.size != size;
}

// ---------------------------------------------------------------- the run

class RunScreen extends StatefulWidget {
  const RunScreen({super.key});
  @override
  State<RunScreen> createState() => _RunState();
}

/// The child rides a cloud on a road with three lanes and goes through the right bubble. Nobody loses.
class _RunState extends QuizState<RunScreen> with SingleTickerProviderStateMixin {
  late final Ticker _tick = createTicker(_step);
  final _now = ValueNotifier<double>(0);
  double _last = 0, _row = 0, _x = 1, _joy = 0, _bump = 0;
  int _lane = 1, _gone = -1;
  bool _resting = false;
  final _stars = <(double, int)>[];
  int stars = 0;

  @override
  (String, String) get title => ('سباق التعلم', 'Learning run');

  @override
  void start() {
    super.start();
    _row = 0;
    _gone = -1;
    _resting = false;
    // a line of stars to pick up before the question comes close
    final lane = r.nextInt(3);
    _stars
      ..clear()
      ..addAll([for (var i = 0; i < 3; i++) (.34 + .1 * i, lane)]);
  }

  @override
  void initState() {
    super.initState();
    _tick.start();
  }

  @override
  void dispose() {
    _tick.dispose();
    _now.dispose();
    super.dispose();
  }

  void _step(Duration d) {
    final t = d.inMicroseconds / 1e6, dt = min(.05, t - _last);
    _last = t;
    if (over || !mounted) return;
    _x += (_lane - _x) * min(1, dt * 11);
    if (!_resting) {
      final before = _row;
      _row += dt / levels['run']![level];
      _stars.removeWhere((s) {
        final at = _row + s.$1;
        if (at < .84) return false;
        if (at > .92) return true;
        if ((_x - s.$2).abs() > .45) return false;
        stars++;
        app.sound.fx(Fx.pop);
        return true;
      });
      if (before < .84 && _row >= .84) _meet();
    }
    _now.value = t;
  }

  void _meet() {
    final i = _x.round().clamp(0, 2);
    _resting = true;
    _gone = i;
    if (q.options[i] == q.answer) {
      _joy = _last;
      return right(next: start, pause: 900);
    }
    _bump = _last;
    wrong();
    // the same question comes again, with the choices in another order
    later(1300, () {
      setState(() {
        q.options.shuffle(r);
        _row = .12;
        _gone = -1;
        _resting = false;
      });
      hear();
    });
  }

  void _go(int lane) {
    if (lane < 0 || lane > 2 || lane == _lane) return;
    app.sound.fx(Fx.tap);
    setState(() => _lane = lane);
  }

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      banner(context),
      scene((z) {
        final w = z.width, h = z.height, sky = h * .26, me = min(h * .3, w * .5);
        // p: 0 far away, 1 at the child's feet
        double y(double p) => sky + (h - sky) * pow(p.clamp(0, 1.3), 2.1) * .9 + h * .02;
        double size(double p) => .16 + .84 * pow(p.clamp(0, 1.3), 1.9);
        double x(num lane, double p) => w / 2 + (lane - 1) * w * .31 * size(p);
        return GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 60) _go(_lane + (v > 0 ? 1 : -1));
          },
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(img('g/sky'), fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: _now,
                  builder: (_, t, _) => CustomPaint(painter: _Road(_resting ? _roadAt : _roadAt = t, _x, y, x, size)),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _now,
                builder: (_, t, _) {
                  Widget thing(num lane, double p, double s, Widget child) {
                    final k = s * size(p);
                    return Positioned(left: x(lane, p) - k / 2, top: y(p) - k * .92, width: k, height: k, child: child);
                  }

                  final lean = (_lane - _x) * .32, joy = t - _joy, bump = t - _bump;
                  final jump = _joy > 0 && joy < .7 ? sin(joy / .7 * pi) * me * .3 : 0.0;
                  final shake = _bump > 0 && bump < .5 ? sin(bump * 40) * 9 * (1 - bump * 2) : 0.0;
                  return Stack(
                    children: [
                      for (final s in _stars.reversed)
                        if (_row + s.$1 < .95) thing(s.$2, _row + s.$1, w * .15, Image.asset(img('r/ui-star'))),
                      for (final (i, o) in q.options.indexed)
                        if (i != _gone || q.options[i] != q.answer)
                          thing(
                            i,
                            _row,
                            w * .29,
                            Opacity(
                              opacity: _gone >= 0 && i != _gone ? .45 : 1,
                              child: Sign(edge: const Color(0xFF61C9FF), child: choice(o)),
                            ),
                          ),
                      Positioned(
                        left: x(_x, .84) - me / 2 + shake,
                        top: y(.84) - me * 1.02 - jump + sin(t * 5) * 4,
                        width: me,
                        height: me * 1.16,
                        child: Transform.rotate(
                          angle: lean,
                          alignment: Alignment.bottomCenter,
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                height: me * .4,
                                child: const CustomPaint(painter: _Cloud()),
                              ),
                              Positioned(left: 0, right: 0, bottom: me * .2, height: me * .96, child: Image.asset(img('r/ch-${app.store.look}'))),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                height: me * .24,
                                child: const CustomPaint(painter: _Cloud(front: true)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              for (var i = 0; i < 3; i++)
                Positioned(
                  left: w / 3 * i,
                  top: sky,
                  bottom: 0,
                  width: w / 3,
                  child: Semantics(
                    button: true,
                    label: app.t('الطريق ${app.store.num(i + 1)}', 'Lane ${i + 1}'),
                    child: GestureDetector(key: ValueKey('lane$i'), behavior: HitTestBehavior.opaque, onTap: () => _go(i)),
                  ),
                ),
              if (score == 0 && _gone < 0 && wrongs == 0)
                Positioned(
                  left: w * .5 + (w * .3) - 30,
                  bottom: h * .05,
                  width: 60,
                  height: 60,
                  child: IgnorePointer(child: Floaty(amount: 10, child: Image.asset(img('r/ui-hand')))),
                ),
            ],
          ),
        );
      }),
    ],
  );
  double _roadAt = 0;
}

class _Road extends CustomPainter {
  const _Road(this.t, this.lane, this.y, this.x, this.size);
  final double t, lane;
  final double Function(double) y, size;
  final double Function(num, double) x;
  @override
  void paint(Canvas canvas, Size z) {
    final top = y(0), all = Rect.fromLTRB(0, top, z.width, z.height);
    canvas.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA9EBA0), Color(0xFF58C56A)],
        ).createShader(all),
    );
    Path strip(double a, double b, double p, double q) => Path()
      ..moveTo(x(a, p), y(p))
      ..lineTo(x(b, p), y(p))
      ..lineTo(x(b, q), y(q))
      ..lineTo(x(a, q), y(q))
      ..close();
    canvas.drawPath(strip(-.72, 2.72, 0, 1.2), Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawPath(strip(-.62, 2.62, 0, 1.2), Paint()..color = const Color(0xFFFFD9A0));
    canvas.drawPath(strip(lane - .5, lane + .5, 0, 1.2), Paint()..color = const Color(0x55FFFFFF));
    for (var i = 0; i < 9; i++) {
      final p = ((i + t * 1.35) % 9) / 9 * 1.15;
      for (final l in [.5, 1.5]) {
        canvas.drawPath(strip(l - .03, l + .03, p, min(1.2, p + .05 + .03 * p)), Paint()..color = Colors.white);
      }
      // round bushes with flowers on both sides
      for (final side in [-1.15, 3.15]) {
        final o = Offset(x(side, p), y(p)), r = z.width * .085 * size(p);
        canvas.drawCircle(o + Offset(0, r * .25), r, Paint()..color = const Color(0xFF2E9A57));
        for (final d in const [Offset(-.55, .1), Offset(.55, .1), Offset(0, -.35)]) {
          canvas.drawCircle(o + d * r, r * .68, Paint()..color = const Color(0xFF3DB768));
          canvas.drawCircle(o + d * r - Offset(r * .15, r * .2), r * .4, Paint()..color = const Color(0xFF6ED98A));
        }
        for (final (k, d) in const [Offset(-.5, -.1), Offset(.5, -.05), Offset(.05, -.65)].indexed) {
          canvas.drawCircle(o + d * r, r * .17, Paint()..color = [const Color(0xFFFF8FB6), Colors.white, const Color(0xFFFFD34D)][(k + i) % 3]);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Road old) => old.t != t || old.lane != lane;
}

class _Cloud extends CustomPainter {
  const _Cloud({this.front = false});
  final bool front;
  @override
  void paint(Canvas canvas, Size z) {
    final w = z.width, h = z.height;
    final puffs = front
        ? const [(.22, .6, .13), (.4, .66, .15), (.6, .66, .15), (.78, .6, .13)]
        : const [(.16, .62, .13), (.34, .5, .17), (.55, .46, .19), (.74, .54, .16), (.87, .66, .12), (.5, .72, .2)];
    if (!front) canvas.drawOval(Rect.fromLTWH(w * .1, h * .86, w * .8, h * .14), Paint()..color = const Color(0x33143B4A));
    for (final (dy, c) in [(.09, const Color(0xFFB9DDF5)), (0.0, Colors.white)]) {
      for (final (x, y, r) in puffs) {
        canvas.drawCircle(Offset(w * x, h * (y + dy)), min(w * r, h * .42), Paint()..color = c);
      }
    }
  }

  @override
  bool shouldRepaint(_Cloud old) => false;
}
