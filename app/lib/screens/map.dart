import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/facts.dart';
import '../core/theme.dart';
import '../widgets/court.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'lesson.dart';
import 'meanings.dart';
import 'surah.dart';

/// The surahs as stops on a garden road. The child's character stands on the next stop.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

const _gap = 160.0;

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

  static Offset at(int i, double w, double head) => Offset(w * (.5 + .23 * sin(i * 1.15)), head + i * _gap);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), s = app.store, list = app.content.surahs, next = s.next(app.content);
    final cur = next == null ? -1 : list.indexOf(next);
    final t = app.t, short = isShort(context), go = s.place(app.content), last = s.lastMemorized(app.content), main = go ?? next ?? last;
    const head = 92.0;
    _scroll ??= ScrollController(initialScrollOffset: max(0, cur * _gap - 20));
    return Scaffold(
      body: Sky(
        place: 'sc-farm',
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                TopBar(
                  title: t('خريطة السور', 'Surah map'),
                  sub: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Image.asset(img('r/ui-star'), width: 18),
                      Text(s.of(s.allStars(app.content), list.length * 3), style: white(15, h: 1.2).copyWith(color: const Color(0xFFFFE9A6))),
                    ],
                  ),
                  end: MoreBulb([
                    if (last != null && last != main)
                      (
                        s.reviewed(last.id) ? 'r/ui-check' : 'r/ui-repeat',
                        '${t(s.bg('راجع آخر ما حفظته', 'راجعي آخر ما حفظته'), 'Review the last one')} · ${t(last.ar, last.en)}',
                        () => _open(last),
                      ),
                    ('r/ui-headphones', t('القارئ', 'Reciter'), () => pickReciter(context)),
                    ('n/ic-tafsir', t('المعاني', 'Meanings'), () => Navigator.push(context, rise<void>(const MeaningsScreen()))),
                  ]),
                ),
                if (main != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
                    child: BigButton(
                      text: '${go != null ? t(s.bg('أكمل', 'أكملي'), 'Go on') : t('أحفظ', 'Memorize')} · ${t('سورة ${main.ar}', 'Surah ${main.en}')}',
                      sub: go == null
                          ? null
                          : t(
                              'الآية ${s.num(min(s.ayahOf(go.id), go.verses.length - 1) + 1)} من ${s.num(go.verses.length)}',
                              'Ayah ${min(s.ayahOf(go.id), go.verses.length - 1) + 1} of ${go.verses.length}',
                            ),
                      picture: 'r/rt-mem',
                      height: short ? 58 : 76,
                      onTap: () => _open(main),
                    ),
                  ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.fromLTRB(12, 4, 12, short ? 8 : 14),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFF9BD23C),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFFFC85C), width: 5),
                      boxShadow: const [BoxShadow(color: Color(0xFFA4543D), offset: Offset(0, 5))],
                    ),
                    child: LayoutBuilder(
                      builder: (_, box) {
                        final w = box.maxWidth, h = head + list.length * _gap + 60;
                        return SingleChildScrollView(
                          controller: _scroll,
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
                                Positioned.fill(child: CustomPaint(painter: _Road(list.length, w, head))),
                                for (var i = 0; i < list.length; i++) _stop(app, list[i], i, at(i, w, head), i == cur),
                                if (cur >= 0)
                                  Positioned(
                                    // on the side away from the stop before it
                                    left: at(cur, w, head).dx + (cur > 0 && at(cur - 1, w, head).dx < at(cur, w, head).dx ? 34 : -108),
                                    top: at(cur, w, head).dy - 74,
                                    child: Hero3(look: s.look, height: 116, onTap: () => _open(list[cur])),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(Surah s) => Navigator.push(context, rise<void>(LessonScreen(surah: s)));

  Widget _stop(App app, Surah x, int i, Offset p, bool now) {
    final s = app.store, done = s.memorized(x.id);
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
                    Text('${ayahCount(s, x.verses.length)} · ${revealed(s, x)}', maxLines: 1, style: txt(12, w: FontWeight.w600, h: 1.25)),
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
  _Road(this.n, this.w, this.head);
  final int n;
  final double w, head;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(w / 2, -20);
    var a = Offset(w / 2, -20);
    for (var i = 0; i < n; i++) {
      final b = _MapScreenState.at(i, w, head), m = (a.dy + b.dy) / 2;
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
  bool shouldRepaint(_Road old) => old.n != n || old.w != w || old.head != head;
}
