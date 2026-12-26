import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/play.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';

/// Tests give their own [Random] here, so that a game always has the same questions.
Random Function() gameRandom = Random.new;

/// What every small game has: a title, stars for the rounds, a happy end, and the teacher's voice.
abstract class GameState<T extends StatefulWidget> extends State<T> {
  late final App app = App.read(context);
  late final int level = levelOf(app.store.age);
  Random r = gameRandom();

  (String, String) get title;

  /// The recorded lines that tell the child what to do.
  List<String> get call => const [];
  int get rounds => 6;
  int score = 0, wrongs = 0;
  bool over = false, wait = false;

  void start();
  Widget board(BuildContext context, App app);

  @override
  void initState() {
    super.initState();
    start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) hear();
    });
  }

  @override
  void dispose() {
    app.sound.stop();
    super.dispose();
  }

  void hear() {
    if (call.isNotEmpty) app.teacher.say(call);
  }

  /// Runs later, unless the game was left or started again.
  int _game = 0;
  void later(int ms, VoidCallback f) {
    final my = _game;
    Timer(Duration(milliseconds: ms), () {
      if (mounted && my == _game) f();
    });
  }

  /// A right answer: a star, and after a moment the next round or the end.
  void right({required VoidCallback next, int pause = 1000}) {
    app.sound.fx(Fx.ok);
    if (score.isEven) app.teacher.praise();
    setState(() {
      score++;
      wait = true;
    });
    later(pause, () {
      setState(() {
        wait = false;
        score >= rounds ? over = true : next();
      });
      if (!over) hear();
    });
  }

  void wrong({bool speak = true}) {
    app.sound.fx(Fx.no);
    if (speak) app.teacher.tryAgain();
    setState(() => wrongs++);
  }

  void _again() {
    _game++;
    setState(() {
      score = wrongs = 0;
      over = wait = false;
      r = gameRandom();
      start();
    });
    hear();
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context);
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 700,
            child: over
                ? WinView(
                    title: t('أحسنت يا ${s.name}', 'Well done ${s.name}'),
                    picture: 'n/badge-medal',
                    lines: const ['ما شاء الله', 'هل نلعب مرة أخرى'],
                    button: t('نلعب مرة أخرى', 'Play again'),
                    buttonPicture: 'r/ui-repeat',
                    onTap: _again,
                    onBack: () => Navigator.pop(context),
                  )
                : Column(
                    children: [
                      TopBar(
                        title: t(title.$1, title.$2),
                        end: call.isEmpty ? null : RoundPic(picture: 'r/ui-ear', size: short ? 48 : 56, label: t('اسمع', 'Listen'), onTap: hear),
                      ),
                      Semantics(
                        label: '${s.num(score)} / ${s.num(rounds)}',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [for (var i = 0; i < rounds; i++) WinStar(on: i < score, size: short || rounds > 7 ? 28 : 36)],
                        ),
                      ),
                      Expanded(
                        child: IgnorePointer(
                          ignoring: wait,
                          child: Padding(padding: EdgeInsets.fromLTRB(12, 8, 12, short ? 8 : 16), child: board(context, app)),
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

/// A white tile with a picture to touch.
class PicTile extends StatelessWidget {
  const PicTile({super.key, required this.picture, required this.label, this.onTap, this.on = false, this.pad = 12, this.child, this.color = Colors.white});
  final String picture, label;
  final VoidCallback? onTap;
  final bool on;
  final double pad;
  final Widget? child;
  final Color color;
  @override
  Widget build(BuildContext context) => Press(
    label: label,
    onTap: onTap,
    fx: Fx.pop,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      alignment: Alignment.center,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: on ? const Color(0xFFD9F8EC) : color,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: on ? good : Colors.white, width: 5),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: child ?? Image.asset(img(picture)),
    ),
  );
}

/// The largest squares that fit [count] things in the room.
class Squares extends StatelessWidget {
  const Squares({super.key, required this.count, required this.item, this.gap = 10, this.max = 190, this.minCols = 1});
  final int count, minCols;
  final double gap, max;
  final Widget Function(int) item;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      var best = 0.0, cols = 1;
      for (var k = min(minCols, count); k <= count; k++) {
        final rows = (count / k).ceil(), s = min((c.maxWidth - gap * (k - 1)) / k, (c.maxHeight - gap * (rows - 1)) / rows);
        if (s > best) (best, cols) = (s, k);
      }
      final s = min(best, max).floorToDouble();
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i += cols)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var k = i; k < min(i + cols, count); k++)
                      Padding(
                        padding: EdgeInsetsDirectional.only(start: k == i ? 0 : gap),
                        child: SizedBox(width: s, height: s, child: item(k)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------- pairs

class PairsScreen extends StatefulWidget {
  const PairsScreen({super.key});
  @override
  State<PairsScreen> createState() => _PairsState();
}

class _PairsState extends GameState<PairsScreen> {
  late PairsGame g;
  @override
  (String, String) get title => ('الأزواج', 'Matching pairs');
  @override
  List<String> get call => const ['اقلب بطاقتين وابحث عن المتشابهتين'];
  @override
  int get rounds => g.cards.length ~/ 2;
  @override
  void start() => g = PairsGame(level, r);

  void _turn(int i) {
    final same = g.turn(i);
    setState(() {});
    if (same == true) {
      app.sound.fx(Fx.ok);
      if (score.isOdd) app.teacher.praise();
      setState(() => score++);
      if (g.over) later(1000, () => setState(() => over = true));
    } else if (same == false) {
      later(900, () => setState(g.hide));
    }
  }

  @override
  Widget board(BuildContext context, App app) => Squares(
    count: g.cards.length,
    item: (i) {
      final up = g.done.contains(i) || g.open.contains(i);
      return Press(
        label: app.t('بطاقة ${app.store.num(i + 1)}', 'Card ${i + 1}'),
        onTap: () => _turn(i),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: up ? 1 : 0),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOut,
          builder: (_, v, _) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .0012)
              ..rotateY((v < .5 ? v : v - 1) * pi),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: v < .5
                    ? app.world.pri
                    : g.done.contains(i)
                    ? const Color(0xFFD9F8EC)
                    : Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: v > .5 && g.done.contains(i) ? good : Colors.white, width: 5),
                boxShadow: [BoxShadow(color: ink.withValues(alpha: .14), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: v < .5 ? FractionallySizedBox(widthFactor: .6, child: Image.asset(img('r/ui-question'))) : Image.asset(img(g.cards[i])),
            ),
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------- odd one out

class OddScreen extends StatefulWidget {
  const OddScreen({super.key});
  @override
  State<OddScreen> createState() => _OddState();
}

class _OddState extends GameState<OddScreen> {
  late ({List<String> items, int answer}) q;
  int _miss = -1;
  @override
  (String, String) get title => ('أين المختلف؟', 'Which one is different?');
  @override
  List<String> get call => score == 0 ? const ['أين الشكل المختلف؟ اضغط عليه'] : const [];
  @override
  void start() {
    q = oddOne(level, r);
    _miss = -1;
  }

  @override
  Widget board(BuildContext context, App app) => Squares(
    count: q.items.length,
    item: (i) => Shake(
      times: i == _miss ? wrongs : 0,
      child: PicTile(
        picture: q.items[i],
        label: app.t('صورة ${app.store.num(i + 1)}', 'Picture ${i + 1}'),
        on: wait && i == q.answer,
        onTap: () {
          if (i == q.answer) return right(next: start);
          _miss = i;
          wrong();
        },
      ),
    ),
  );
}

// ---------------------------------------------------------------- how many

class CountScreen extends StatefulWidget {
  const CountScreen({super.key});
  @override
  State<CountScreen> createState() => _CountState();
}

class _CountState extends GameState<CountScreen> {
  Ask<int>? q;
  String _pic = things.first;
  final _counted = <int>[];
  int _miss = -1;
  @override
  (String, String) get title => ('كم العدد؟', 'How many?');
  @override
  List<String> get call => const ['عد الأشكال، ثم اختر الرقم الصحيح'];
  @override
  void start() {
    q = howMany(level, r, not: q?.answer);
    _pic = r.of(things.where((x) => x != _pic).toList());
    _counted.clear();
    _miss = -1;
  }

  static const _names = ['صفر', 'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة', 'ستة', 'سبعة', 'ثمانية', 'تسعة', 'عشرة', 'أحد عشر', 'اثنا عشر'];

  /// Touching the pictures counts them aloud.
  void _count(int i) {
    if (_counted.contains(i)) return;
    setState(() => _counted.add(i));
    app.teacher.say([_names[_counted.length]]);
  }

  @override
  Widget board(BuildContext context, App app) {
    final a = q!, short = isShort(context);
    return Column(
      children: [
        Expanded(
          child: Panel(
            radius: 34,
            child: Squares(
              count: a.answer,
              max: 130,
              item: (i) {
                final k = _counted.indexOf(i);
                return Press(
                  label: app.store.num(i + 1),
                  fx: Fx.pop,
                  onTap: () => _count(i),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(scale: k < 0 ? .94 : .8, duration: const Duration(milliseconds: 300), curve: Curves.elasticOut, child: Image.asset(img(_pic))),
                      if (k >= 0)
                        Align(
                          alignment: Alignment.bottomRight,
                          child: CircleAvatar(
                            radius: 17,
                            backgroundColor: app.world.pri,
                            child: Text(app.store.num(k + 1), style: disp(20, color: Colors.white, h: 1.2)),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: short ? 84 : 116,
          child: Row(
            children: [
              for (final n in a.options)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Shake(
                      times: n == _miss ? wrongs : 0,
                      child: PicTile(
                        picture: '',
                        label: app.store.num(n),
                        on: wait && n == a.answer,
                        color: const Color(0xFFFFF1C9),
                        pad: 4,
                        onTap: () {
                          if (n == a.answer) return right(next: start);
                          _miss = n;
                          _counted.clear();
                          wrong();
                        },
                        child: FittedBox(child: Text(app.store.num(n), style: disp(56, h: 1.2))),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- what comes next

class NextScreen extends StatefulWidget {
  const NextScreen({super.key});
  @override
  State<NextScreen> createState() => _NextState();
}

class _NextState extends GameState<NextScreen> {
  late Ask<String> q;
  String _miss = '';
  @override
  (String, String) get title => ('ماذا يأتي بعد؟', 'What comes next?');
  @override
  List<String> get call => score == 0 ? const ['ما الشكل الذي يكمل النمط'] : const [];
  @override
  void start() {
    q = whatNext(level, r);
    _miss = '';
  }

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      Expanded(
        flex: 3,
        child: Panel(
          radius: 34,
          child: Squares(
            count: q.shown.length + 1,
            minCols: 3,
            max: 120,
            item: (i) => i < q.shown.length
                ? Image.asset(img(q.shown[i]))
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: Curves.elasticOut,
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: wait
                        ? Image.asset(img(q.answer), key: const ValueKey('a'))
                        : Floaty(
                            key: const ValueKey('q'),
                            amount: 0,
                            tilt: 0,
                            scale: .08,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1C9),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: app.world.acc, width: 4),
                              ),
                              child: Image.asset(img('r/ui-question')),
                            ),
                          ),
                  ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Expanded(
        flex: 2,
        child: Squares(
          count: q.options.length,
          max: 150,
          item: (i) => Shake(
            times: q.options[i] == _miss ? wrongs : 0,
            child: PicTile(
              picture: q.options[i],
              label: app.t('اختيار ${app.store.num(i + 1)}', 'Choice ${i + 1}'),
              on: wait && q.options[i] == q.answer,
              onTap: () {
                if (q.options[i] == q.answer) return right(next: start, pause: 1200);
                _miss = q.options[i];
                wrong();
              },
            ),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------- remember the order

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});
  @override
  State<OrderScreen> createState() => OrderState();
}

class OrderState extends GameState<OrderScreen> {
  late OrderGame g;
  int _lit = -1;
  @override
  (String, String) get title => ('تذكر الترتيب', 'Remember the order');
  @override
  List<String> get call => const ['راقب الألوان جيدا، ثم اضغطها بالترتيب نفسه'];
  @override
  int get rounds => g.goal;
  @override
  void start() {
    g = OrderGame(level, r);
    wait = true;
    later(level == 0 ? 3600 : 3000, _show);
  }

  static const _pads = [
    (Color(0xFFFFC23D), 'r/sk-star', Fx.chirp),
    (Color(0xFFFF7E8C), 'r/sk-heart', Fx.drop),
    (Color(0xFF6FB7FF), 'r/sk-butterfly', Fx.knock),
    (Color(0xFF7ED99A), 'r/sk-flower', Fx.splash),
  ];

  void _show([int i = 0]) {
    if (i >= g.order.length) {
      setState(() => wait = false);
      return;
    }
    setState(() {
      wait = true;
      _lit = g.order[i];
    });
    app.sound.fx(_pads[_lit].$3);
    later(560, () {
      setState(() => _lit = -1);
      later(240, () => _show(i + 1));
    });
  }

  void _touch(int i) {
    app.sound.fx(_pads[i].$3);
    setState(() => _lit = i);
    later(220, () => setState(() => _lit = _lit == i ? -1 : _lit));
    if (!g.touch(i)) {
      wrong();
      setState(() => wait = true);
      later(1900, _show);
      return;
    }
    if (!g.finished) return;
    setState(() {
      score++;
      wait = true;
    });
    if (g.over) return later(900, () => setState(() => over = true));
    if (score.isEven) app.teacher.praise();
    later(1300, () {
      g.more();
      _show();
    });
  }

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      SizedBox(
        height: 40,
        child: FitText(wait ? app.t('انظر جيدا', 'Look well') : app.t('دورك الآن', 'Your turn'), lines: 1, max: 26, style: (z) => disp(z, color: app.world.pri, h: 1.3)),
      ),
      Expanded(
        child: Shake(
          times: wrongs,
          child: Squares(
            count: 4,
            max: 230,
            gap: 16,
            item: (i) => GestureDetector(
              onTapDown: wait ? null : (_) => _touch(i),
              child: Semantics(
                button: true,
                label: app.store.num(i + 1),
                child: AnimatedScale(
                  scale: _lit == i ? 1.07 : 1,
                  duration: const Duration(milliseconds: 140),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: Color.lerp(_pads[i].$1, _lit == i ? Colors.white : const Color(0xFF5B7086), _lit == i ? .35 : .12),
                      borderRadius: BorderRadius.circular(42),
                      border: Border.all(color: Colors.white, width: _lit == i ? 9 : 5),
                      boxShadow: [
                        BoxShadow(
                          color: _pads[i].$1.withValues(alpha: _lit == i ? .95 : .25),
                          blurRadius: _lit == i ? 34 : 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Opacity(opacity: _lit == i ? 1 : .86, child: Image.asset(img(_pads[i].$2))),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------- letter balloons

class BalloonsScreen extends StatefulWidget {
  const BalloonsScreen({super.key});
  @override
  State<BalloonsScreen> createState() => _BalloonsState();
}

class _BalloonsState extends GameState<BalloonsScreen> with SingleTickerProviderStateMixin {
  late Ask<int> q;
  int? _last;
  int _popped = -1, _miss = -1;
  late final _rise = AnimationController(
    vsync: this,
    duration: Duration(seconds: const [13, 11, 9][level]),
  )..repeat();
  late final _names = app.content.sara.keys.toList().sublist(39, 67);

  @override
  (String, String) get title => ('أين الحرف؟', 'Find the letter');
  @override
  int get rounds => const [5, 6, 8][level];
  @override
  List<String> get call => app.store.isAr ? ['أين حرف ${_names[q.answer]}'] : ['أين الحرف الإنجليزي ${_letter(q.answer)}'];
  String _letter(int i) => app.store.isAr ? arabicLetters[i] : String.fromCharCode(65 + i);

  @override
  void start() {
    q = letterAsk(level, r, app.store.isAr ? 28 : 26, not: _last);
    _last = q.answer;
    _popped = _miss = -1;
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  /// Turns the colour of the one balloon picture into others.
  static ColorFilter _hue(double deg) {
    final a = deg * pi / 180, c = cos(a), s = sin(a);
    return ColorFilter.matrix([
      .213 + c * .787 - s * .213, .715 - c * .715 - s * .715, .072 - c * .072 + s * .928, 0, 0, //
      .213 - c * .213 + s * .143, .715 + c * .285 + s * .140, .072 - c * .072 - s * .283, 0, 0,
      .213 - c * .213 - s * .787, .715 - c * .715 + s * .715, .072 + c * .928 + s * .072, 0, 0,
      0, 0, 0, 1, 0,
    ]);
  }

  static const _hues = [0.0, 145.0, 224.0, 67.0];

  @override
  Widget board(BuildContext context, App app) => Column(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: app.world.acc, width: 4),
        ),
        child: Text(_letter(q.answer), style: disp(isShort(context) ? 40 : 52, h: 1.35)),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(image: AssetImage(img('g/sky')), fit: BoxFit.cover),
            ),
            child: LayoutBuilder(
              builder: (_, c) {
                final n = q.options.length, w = min(c.maxWidth / n * .96, c.maxHeight * .36), h = w * 1.21;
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
    label: _letter(x),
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
              colorFilter: _hue(hue),
              child: Image.asset(img('g/balloon'), fit: BoxFit.fill),
            ),
            Align(
              alignment: const Alignment(0, -.35),
              child: FractionallySizedBox(
                heightFactor: .6,
                child: FittedBox(
                  child: Text(
                    _letter(x),
                    style: disp(60, color: Colors.white, h: 1.3).copyWith(
                      shadows: [Shadow(color: ink.withValues(alpha: .45), blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- steps of wudu

class WuduScreen extends StatefulWidget {
  const WuduScreen({super.key});
  @override
  State<WuduScreen> createState() => _WuduState();
}

class _WuduState extends GameState<WuduScreen> {
  late List<int> _choices;
  int _miss = -1;
  @override
  (String, String) get title => ('خطوات الوضوء', 'Wudu steps');
  @override
  int get rounds => wuduSteps.length;
  @override
  List<String> get call => [if (score == 0 && !wait) 'رتب خطوات الوضوء', wuduSteps[min(score, 7)].$3];
  @override
  void start() {
    _choices = wuduChoices(level, score, r);
    _miss = -1;
  }

  String _pic(int i) => app.store.girl && (i == 3 || i == 5) ? '${wuduSteps[i].$1}-girl' : wuduSteps[i].$1;

  void _wash(int i) {
    if (i != score) {
      _miss = i;
      wrong(speak: false);
      return hear();
    }
    app.sound.fx(Fx.splash);
    setState(() {
      score++;
      wait = true;
    });
    later(1100, () {
      setState(() {
        wait = false;
        score == 8 ? over = true : start();
      });
      if (!over) hear();
    });
  }

  @override
  Widget board(BuildContext context, App app) {
    final now = wait ? score - 1 : score, short = isShort(context);
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 8; i++)
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.all(2),
                    padding: const EdgeInsets.all(3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < score ? const Color(0xFFD9F8EC) : Colors.white,
                      border: Border.all(
                        color: i < score
                            ? good
                            : i == score
                            ? app.world.acc
                            : app.world.line,
                        width: 3,
                      ),
                    ),
                    child: i < score ? Image.asset(img(_pic(i))) : FittedBox(child: Text(app.store.num(i + 1), style: disp(22, h: 1.2))),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: short ? 60 : 84,
          child: Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: FitText(app.t(wuduSteps[now].$3, wuduSteps[now].$4), lines: 2, max: 28, style: (z) => disp(z, h: 1.25)),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Squares(
            count: _choices.length,
            max: 240,
            gap: 14,
            item: (k) {
              final i = _choices[k], ok = wait && i == now;
              return Shake(
                times: i == _miss ? wrongs : 0,
                child: AnimatedScale(
                  scale: ok ? 1.06 : 1,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  child: PicTile(
                    picture: '',
                    label: app.t(wuduSteps[i].$2, wuduSteps[i].$4),
                    on: ok,
                    onTap: () => _wash(i),
                    child: Column(
                      children: [
                        Expanded(child: Image.asset(img(_pic(i)))),
                        SizedBox(
                          height: 30,
                          child: FitText(
                            app.t(wuduSteps[i].$2, const ['Hands', 'Mouth', 'Nose', 'Face', 'Arms', 'Head', 'Ears', 'Feet'][i]),
                            lines: 1,
                            max: 24,
                            min: 10,
                            style: (z) => disp(z, h: 1.2),
                          ),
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
    );
  }
}
