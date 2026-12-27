import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/theme.dart';
import '../widgets/kid.dart';
import 'lesson.dart';
import 'meanings.dart';

/// The surahs as stops on a garden road. The child's character stands on the next stop.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

const _gap = 150.0, _head = 130.0;

class _MapScreenState extends State<MapScreen> {
  ScrollController? _scroll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) App.read(context).teacher.say(['اختر سورة لنحفظها معا خطوة بخطوة']);
    });
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  static Offset at(int i, double w) => Offset(w * (.5 + .23 * sin(i * 1.15)), _head + i * _gap);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), s = app.store, list = app.content.surahs, next = s.next(app.content);
    final cur = next == null ? -1 : list.indexOf(next);
    _scroll ??= ScrollController(initialScrollOffset: max(0, cur * _gap - 120));
    return Scaffold(
      backgroundColor: const Color(0xFF9BD23C),
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (_, box) {
              final w = box.maxWidth, h = _head + list.length * _gap + 60;
              return SingleChildScrollView(
                controller: _scroll,
                child: Center(
                  child: Container(
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(img('n/map-tile')),
                        repeat: ImageRepeat.repeatY,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: CustomPaint(painter: _Road(list.length, w))),
                        for (var i = 0; i < list.length; i++) _stop(app, list[i], i, w, i == cur),
                        if (cur >= 0)
                          Positioned(
                            // on the side away from the stop before it
                            left: at(cur, w).dx + (cur > 0 && at(cur - 1, w).dx < at(cur, w).dx ? 34 : -108),
                            top: at(cur, w).dy - 74,
                            child: Hero3(look: s.look, height: 116, onTap: () => _open(list[cur])),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  RoundPic(picture: 'r/ui-back', flip: s.isAr, label: app.t('رجوع', 'Back'), onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Press(
                          label: app.t('معاني السور', 'Meanings of the surahs'),
                          onTap: () => Navigator.push(context, rise<void>(const MeaningsScreen())),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 14, 4),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .94), borderRadius: BorderRadius.circular(99)),
                            child: Row(
                              children: [
                                Image.asset(img('r/ui-bulb'), width: 34),
                                const SizedBox(width: 4),
                                Text(app.t('المعاني', 'Meanings'), style: disp(19, h: 1.2)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 16, 4),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .94), borderRadius: BorderRadius.circular(99)),
                    child: Row(
                      children: [
                        Image.asset(img('r/ui-star'), width: 36, height: 36),
                        const SizedBox(width: 6),
                        Text(s.of(s.allStars(app.content), list.length * 3), style: disp(21, h: 1.2)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _open(Surah s) => Navigator.push(context, rise<void>(LessonScreen(surah: s)));

  Widget _stop(App app, Surah x, int i, double w, bool now) {
    final p = at(i, w), s = app.store, done = s.memorized(x.id);
    final ball = Container(
      width: 84,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: now
              ? const [Color(0xFFFFDF7E), Color(0xFFFFC02E)]
              : done
              ? const [Color(0xFFD3F7EA), Color(0xFF8FE3C8)]
              : const [Color(0xFF12857D), Color(0xFF006761)],
        ),
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .28), blurRadius: 8, offset: const Offset(0, 6))],
      ),
      child: done
          ? Image.asset(img('n/badge-star'), width: 54, height: 54)
          : Text(app.store.num(i + 1), style: disp(34, color: now ? ink : Colors.white, h: 1.2)),
    );
    return Positioned(
      left: p.dx - 70,
      top: p.dy - 42,
      width: 140,
      child: Press(
        label: app.t('سورة ${x.ar}', 'Surah ${x.en}'),
        onTap: () => _open(x),
        child: Column(
          children: [
            now ? Floaty(amount: 0, tilt: 0, scale: .07, period: const Duration(milliseconds: 1500), child: ball) : ball,
            Transform.translate(
              offset: const Offset(0, -6),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 1, 12, 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: ink.withValues(alpha: .15), blurRadius: 6, offset: const Offset(0, 3))],
                ),
                child: Column(
                  children: [
                    Text(app.t(x.ar, x.en), maxLines: 1, style: disp(18, h: 1.3)),
                    Stars(s.stars(x.id), size: 19),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Road extends CustomPainter {
  _Road(this.n, this.w);
  final int n;
  final double w;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(w / 2, -20);
    var a = Offset(w / 2, -20);
    for (var i = 0; i < n; i++) {
      final b = _MapScreenState.at(i, w), m = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, m, b.dx, m, b.dx, b.dy);
      a = b;
    }
    Paint line(Color c, double t) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = t
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path.shift(const Offset(0, 5)), line(const Color(0x33142E48), 50));
    canvas.drawPath(path, line(const Color(0xFFE3B878), 48));
    canvas.drawPath(path, line(const Color(0xFFF7DDAA), 38));
    final dots = Paint()..color = Colors.white.withValues(alpha: .85);
    for (final m in path.computeMetrics()) {
      for (var d = 20.0; d < m.length; d += 26) {
        canvas.drawCircle(m.getTangentForOffset(d)!.position, 3.6, dots);
      }
    }
  }

  @override
  bool shouldRepaint(_Road old) => old.n != n || old.w != w;
}
