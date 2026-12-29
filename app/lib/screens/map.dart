import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/facts.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/quran.dart';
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
    final short = isShort(context), go = s.place(app.content), last = s.lastMemorized(app.content);
    final bar = short ? 48.0 : 56.0, card = go == null && last == null ? 0.0 : (short ? 68.0 : 84.0);
    // the first stop stands under the cards, which stay at the top
    final top = MediaQuery.paddingOf(context).top + 10 + bar + (card > 0 ? card + 8 : 0), head = top + 86;
    _scroll ??= ScrollController(initialScrollOffset: max(0, cur * _gap - 20));
    return Scaffold(
      backgroundColor: const Color(0xFF9BD23C),
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (_, box) {
              final w = box.maxWidth, h = head + list.length * _gap + 60;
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
                ),
              );
            },
          ),
          // the stops go away softly under the cards
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: top + 14,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, .86, 1],
                    colors: [Color(0xFFBFE58A), Color(0xF2BFE58A), Color(0x00BFE58A)],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column560(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      SizedBox(
                        height: bar,
                        child: Row(
                          spacing: 6,
                          children: [
                            RoundPic(picture: 'r/ui-back', flip: s.isAr, size: bar, label: app.t('رجوع', 'Back'), onTap: () => Navigator.pop(context)),
                            Expanded(
                              flex: 5,
                              child: ActionTile(
                                picture: 'r/ui-headphones',
                                text: app.t('القارئ', 'Reciter'),
                                wide: true,
                                height: bar,
                                onTap: () => pickReciter(context),
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: ActionTile(
                                picture: 'r/ui-question',
                                text: app.t('المعاني', 'Meanings'),
                                wide: true,
                                height: bar,
                                onTap: () => Navigator.push(context, rise<void>(const MeaningsScreen())),
                              ),
                            ),
                            Expanded(
                              flex: 5,
                              child: Semantics(
                                label: app.t('نجومي', 'My stars'),
                                child: Container(
                                  height: bar,
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(color: const Color(0xFFFFF1CC), borderRadius: BorderRadius.circular(99)),
                                  child: Row(
                                    children: [
                                      Image.asset(img('r/ui-star'), width: bar * .5),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: FitText(
                                          s.of(s.allStars(app.content), list.length * 3),
                                          lines: 1,
                                          max: 19,
                                          min: 9,
                                          style: (z) => disp(z, h: 1.2),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (card > 0)
                        SizedBox(
                          height: card,
                          child: Row(
                            spacing: 8,
                            children: [
                              if (go != null)
                                Expanded(
                                  child: _card(
                                    app,
                                    go,
                                    'r/ui-play',
                                    app.world.acc,
                                    app.t(s.bg('أكمل من حيث توقفت', 'أكملي من حيث توقفت'), 'Go on from here'),
                                    app.t(
                                      'الآية ${s.num(min(s.ayahOf(go.id), go.verses.length - 1) + 1)} من ${s.num(go.verses.length)}',
                                      'Ayah ${min(s.ayahOf(go.id), go.verses.length - 1) + 1} of ${go.verses.length}',
                                    ),
                                  ),
                                ),
                              if (last != null)
                                Expanded(
                                  child: _card(
                                    app,
                                    last,
                                    s.reviewed(last.id) ? 'r/ui-check' : 'r/ui-repeat',
                                    good,
                                    app.t(s.bg('راجع آخر ما حفظته', 'راجعي آخر ما حفظته'), 'Review the last one'),
                                    ayahCount(s, last.verses.length),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(App app, Surah x, String pic, Color edge, String what, String sub) {
    final name = app.t('سورة ${x.ar}', 'Surah ${x.en}');
    return Press(
      label: '$what، $name، $sub',
      onTap: () => _open(x),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: edge, width: 3),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .14), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: LayoutBuilder(
          builder: (_, box) => Row(
            children: [
              Image.asset(img(pic), width: min(box.maxHeight * .72, 46)),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      flex: 4,
                      child: FitText(what, lines: 1, max: 15, min: 8, style: (z) => txt(z, w: FontWeight.w600, h: 1.2)),
                    ),
                    Expanded(flex: 5, child: FitText(name, lines: 1, max: 20, min: 9, style: (z) => disp(z, h: 1.2))),
                    Expanded(
                      flex: 4,
                      child: FitText(sub, lines: 1, max: 15, min: 8, style: (z) => txt(z, color: mute, h: 1.2)),
                    ),
                  ],
                ),
              ),
            ],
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
