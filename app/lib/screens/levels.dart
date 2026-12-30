import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/play.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'play.dart';
import 'sports.dart';

/// What the child wants to learn in the balloons, the ball games and the run. The last choice is remembered.
class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key, required this.next});

  /// The screen that opens after the choice.
  final Widget Function() next;
  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  static const _tints = [Color(0xFFFFE7A8), Color(0xFFCDEBFF), Color(0xFFD8F5DC), Color(0xFFFFD6E5), Color(0xFFE7DBFF), Color(0xFFFFDDC2)];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) App.read(context).teacher.say(['ماذا تحب أن تتعلم باللعب اليوم']);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    return Scaffold(
      body: Sky(
        place: 'sc-farm',
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(title: t(s.bg('ماذا تحب أن تتعلم؟', 'ماذا تحبين أن تتعلمي؟'), 'What do you want to learn?')),
                Expanded(
                  child: Pages(
                    count: topics.length,
                    maxCols: 2,
                    tall: 1.1,
                    tile: const Size(120, 104),
                    item: (_, i) {
                      final x = topics[i], on = s.topic == x.$1;
                      return Pulse(
                        on: on,
                        child: Press(
                          label: t(x.$2, x.$3),
                          fx: Fx.pop,
                          onTap: () {
                            s.topic = x.$1;
                            Navigator.pushReplacement(context, rise<void>(widget.next()));
                          },
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                            decoration: BoxDecoration(
                              color: _tints[i],
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(color: on ? app.world.pri : Colors.white, width: on ? 6 : 4),
                              boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 12, offset: const Offset(0, 5))],
                            ),
                            child: Column(
                              children: [
                                Expanded(child: TopicPicture(x.$1)),
                                SizedBox(
                                  height: isShort(context) ? 32 : 44,
                                  child: FitText(t(x.$2, x.$3), lines: 1, max: 26, min: 11, style: (z) => disp(z, h: 1.25)),
                                ),
                              ],
                            ),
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

/// Three things of a topic side by side, so it is clear without reading.
class TopicPicture extends StatelessWidget {
  const TopicPicture(this.topic, {super.key});
  final String topic;

  @override
  Widget build(BuildContext context) {
    Widget sign(String x, int color) => FittedBox(
      child: Text(x, style: disp(60, color: Color(quizColors[color].$1), h: 1.3)),
    );
    Widget shape(int i) => CustomPaint(painter: ShapePainter(i), size: Size.infinite);
    Widget color(int i) => FractionallySizedBox(
      widthFactor: .82,
      heightFactor: .82,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          gradient: RadialGradient(
            center: const Alignment(-.4, -.5),
            colors: [Color.lerp(Color(quizColors[i].$1), Colors.white, .45)!, Color(quizColors[i].$1)],
          ),
        ),
      ),
    );
    final three = switch (topic) {
      'let' => [sign('أ', 0), sign('ب', 2), sign('ت', 3)],
      'en' => [sign('A', 0), sign('B', 2), sign('C', 3)],
      'num' => [sign('1', 0), sign('2', 2), sign('3', 3)],
      'shp' => [shape(0), shape(2), shape(3)],
      'col' => [color(0), color(1), color(2)],
      _ => [sign('ب', 2), sign('A', 0), shape(3)],
    };
    return LayoutBuilder(
      builder: (_, c) {
        // one above two, as large as the tile lets them be
        final k = min(c.maxWidth / 2.1, c.maxHeight / 1.86);
        return Center(
          child: SizedBox(
            width: k * 2,
            height: k * 1.8,
            child: Stack(
              children: [
                for (final (i, x) in three.indexed)
                  Positioned(
                    left: const [.5, 0.0, 1.0][i] * k,
                    top: const [0.0, .8, .8][i] * k,
                    width: k,
                    height: k,
                    child: Floaty(
                      amount: 2,
                      tilt: .05,
                      period: Duration(milliseconds: 2300 + 260 * i),
                      child: Container(
                        margin: EdgeInsets.all(k * .04),
                        padding: EdgeInsets.all(k * .04),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .8)),
                        child: x,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The ten levels of a game on a path through the garden. The stars of a level are kept, and a finished level opens the next.
class LevelMap extends StatefulWidget {
  const LevelMap({super.key, required this.id, required this.title, required this.game});

  /// The name of the game in the saved record (see [levelIds]).
  final String id;
  final (String, String) title;
  final Widget Function() game;
  @override
  State<LevelMap> createState() => _LevelMapState();
}

class _LevelMapState extends State<LevelMap> {
  int _no = -1, _shakes = 0;

  void _open(int i) {
    final app = App.read(context);
    if (i >= app.store.levelsOpen(widget.id)) {
      app.sound.fx(Fx.no);
      setState(() {
        _no = i;
        _shakes++;
      });
      return;
    }
    Navigator.push(context, rise<void>(Level.of(widget.id, i, widget.game)));
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context), open = s.levelsOpen(widget.id);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFACD836),
          image: DecorationImage(image: AssetImage(img('n/map-tile')), repeat: ImageRepeat.repeatY, fit: BoxFit.fitWidth, alignment: Alignment.topCenter),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .93), borderRadius: BorderRadius.circular(34)),
                child: TopBar(
                  title: t(widget.title.$1, widget.title.$2),
                  end: Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(6, 2, 12, 2),
                    decoration: BoxDecoration(color: const Color(0xFFFFE9A2), borderRadius: BorderRadius.circular(30)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(img('r/ui-star'), width: short ? 26 : 32),
                        const SizedBox(width: 4),
                        Text(s.num(s.gameStars(widget.id)), style: disp(short ? 20 : 24, h: 1.3)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column560(
                  max: 640,
                  child: LayoutBuilder(
                    builder: (_, c) {
                      final row = c.maxHeight / 5, size = min(row * .74, c.maxWidth * .3);
                      // from the bottom up, two in a row, turning at the edges
                      Offset at(int i) {
                        final r = i ~/ 2, second = i.isOdd, left = r.isEven != second;
                        final x = left ? .26 : .74, y = c.maxHeight - row * (r + .44 + (second ? .24 : 0));
                        return Offset(c.maxWidth * (s.isAr ? 1 - x : x), y);
                      }

                      final spots = [for (var i = 0; i < 10; i++) at(i)];
                      return Stack(
                        children: [
                          Positioned.fill(child: CustomPaint(painter: _Path(spots, open - 1, size))),
                          for (var i = 0; i < 10; i++)
                            Positioned(
                              left: spots[i].dx - size / 2,
                              top: spots[i].dy - size / 2,
                              width: size,
                              height: size,
                              child: Shake(times: i == _no ? _shakes : 0, child: _spot(app, i, open, size)),
                            ),
                          if (s.gameStars(widget.id) == 0)
                            Positioned(
                              left: spots[0].dx + size * .1,
                              top: spots[0].dy,
                              width: size * .62,
                              child: IgnorePointer(child: Floaty(amount: 9, child: Image.asset(img('r/ui-hand')))),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _spot(App app, int i, int open, double size) {
    final locked = i >= open, now = i == open - 1, stars = app.store.levelStars(widget.id, i);
    final edge = locked
        ? const Color(0xFF7D84B8)
        : now
        ? const Color(0xFFDF5421)
        : const Color(0xFF087D92);
    return Press(
      key: ValueKey('level$i'),
      label: app.t('المرحلة ${app.store.num(i + 1)}', 'Level ${i + 1}'),
      fx: locked ? Fx.tap : Fx.pop,
      onTap: () => _open(i),
      child: Pulse(
        on: now,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: now ? const Color(0xFFFFE750) : Colors.white, width: size * .07),
                gradient: RadialGradient(
                  center: const Alignment(-.2, -1),
                  radius: 1.3,
                  colors: locked
                      ? const [Color(0xFFF1F3FF), Color(0xFFADB8E1)]
                      : now
                      ? const [Color(0xFFFFDD62), Color(0xFFFF902D)]
                      : const [Color(0xFF72FBE4), Color(0xFF11BAB1)],
                ),
                boxShadow: [
                  BoxShadow(color: edge, offset: Offset(0, size * .07)),
                  BoxShadow(color: ink.withValues(alpha: .25), blurRadius: 10, offset: Offset(0, size * .13)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    app.store.num(i + 1),
                    style: disp(size * .4, color: locked ? const Color(0xFF545585) : Colors.white, h: 1.05).copyWith(
                      shadows: locked ? null : [Shadow(color: edge, blurRadius: 3, offset: const Offset(0, 2))],
                    ),
                  ),
                  if (!locked) Stars(stars, size: size * .21) else Image.asset(img('r/ui-lock'), height: size * .26),
                ],
              ),
            ),
            if (now)
              Positioned(
                top: -size * .3,
                right: -size * .3,
                width: size * .62,
                child: IgnorePointer(child: Floaty(amount: 5, child: Image.asset(img('r/ch-${app.store.look}-h')))),
              ),
            if (i == 9 && !now)
              Positioned(
                top: -size * .16,
                right: -size * .34,
                width: size * .6,
                child: IgnorePointer(child: Image.asset(img('n/badge-trophy'))),
              ),
          ],
        ),
      ),
    );
  }
}

/// A path between the levels; the part already walked is green.
class _Path extends CustomPainter {
  const _Path(this.spots, this.done, this.size);
  final List<Offset> spots;
  final int done;
  final double size;

  Path _until(int n, Size z) {
    final p = Path()..moveTo(spots[0].dx, spots[0].dy);
    for (var i = 1; i <= n; i++) {
      final a = spots[i - 1], b = spots[i];
      if (i.isOdd) {
        final m = (a.dx + b.dx) / 2;
        p.cubicTo(m, a.dy, m, b.dy, b.dx, b.dy);
      } else {
        // the turn at the edge
        final out = (a.dx > z.width / 2 ? 1 : -1) * size * .5;
        p.cubicTo(a.dx + out, a.dy, b.dx + out, b.dy, b.dx, b.dy);
      }
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size z) {
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size * w;
    final all = _until(9, z);
    canvas.drawPath(all.shift(Offset(0, size * .06)), line(const Color(0x55A26529), .48));
    canvas.drawPath(all, line(const Color(0xFFFFF8D7), .46));
    canvas.drawPath(all, line(const Color(0xFFFFC765), .34));
    if (done > 0) canvas.drawPath(_until(done, z), line(const Color(0xFF31D3B9), .34));
    for (final m in all.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += size * .22) {
        canvas.drawPath(m.extractPath(d, d + size * .09), line(Colors.white, .06));
      }
    }
  }

  @override
  bool shouldRepaint(_Path old) => old.done != done || old.size != size || old.spots.first != spots.first;
}
