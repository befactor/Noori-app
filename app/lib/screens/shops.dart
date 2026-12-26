import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/play.dart';
import '../core/app.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'play.dart';

/// The customer with what it wants in a bubble.
class _Customer extends StatelessWidget {
  const _Customer({required this.who, required this.happy, required this.wish});
  final String who;
  final bool happy;
  final Widget wish;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 5,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          transitionBuilder: (c, a) => SlideTransition(
            position: Tween(begin: const Offset(0, .6), end: Offset.zero).animate(a),
            child: FadeTransition(opacity: a, child: c),
          ),
          child: Floaty(
            key: ValueKey(who),
            amount: happy ? 9 : 2,
            tilt: happy ? .08 : .02,
            period: Duration(milliseconds: happy ? 700 : 2600),
            child: Align(alignment: Alignment.bottomCenter, child: Image.asset(img(who))),
          ),
        ),
      ),
      Expanded(
        flex: 6,
        child: Container(
          margin: const EdgeInsetsDirectional.only(start: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .96),
            borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(28),
              topEnd: Radius.circular(28),
              bottomEnd: Radius.circular(28),
              bottomStart: Radius.circular(6),
            ),
            boxShadow: [BoxShadow(color: ink.withValues(alpha: .12), blurRadius: 12, offset: const Offset(0, 5))],
          ),
          child: happy
              ? Pulse(
                  child: Padding(padding: const EdgeInsets.all(8), child: Image.asset(img('r/sk-heart'))),
                )
              : wish,
        ),
      ),
    ],
  );
}

/// The shop behind the counter.
class _Shop extends StatelessWidget {
  const _Shop({required this.picture, required this.child});
  final String picture;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(34),
      border: Border.all(color: Colors.white, width: 5),
      image: DecorationImage(image: AssetImage(img(picture)), fit: BoxFit.cover, alignment: Alignment.bottomCenter),
      boxShadow: [BoxShadow(color: ink.withValues(alpha: .12), blurRadius: 14, offset: const Offset(0, 5))],
    ),
    child: child,
  );
}

/// An ice cream cone made of the parts added so far.
class Cone extends StatelessWidget {
  const Cone(this.parts, {super.key, required this.balls});
  final List<String> parts;

  /// How many balls the finished cone has: it keeps its size while it grows.
  final int balls;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final tall = 1.24 - .3 + 1.0 + .56 * (balls - 1) + .42, w = min(c.maxHeight / tall, c.maxWidth / 1.2);
      final scoopParts = parts.where(scoops.contains).toList(), topBase = (1.24 - .3 + .56 * (scoopParts.length - 1)) * w;
      Widget at(double bottom, double width, String p) => Positioned(
        key: ValueKey('$p$bottom'),
        bottom: bottom,
        left: (1.2 * w - width) / 2,
        width: width,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: 0),
          duration: const Duration(milliseconds: 460),
          curve: Curves.bounceOut,
          builder: (_, v, ch) => Transform.translate(offset: Offset(0, -w * v), child: ch),
          child: Image.asset(img(p)),
        ),
      );
      return Center(
        child: SizedBox(
          width: 1.2 * w,
          height: tall * w,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (parts.contains('g/cone')) at(0, w, 'g/cone'),
              for (final (i, p) in scoopParts.indexed) at((1.24 - .3 + .56 * i) * w, 1.12 * w, p),
              for (final p in parts.where((p) => p == 'g/syrup' || p == 'g/berry')) at(topBase + .36 * w, .98 * w, p),
              if (parts.contains('g/sprinkles')) at(topBase + .56 * w, .62 * w, 'g/sprinkles'),
              if (parts.contains('g/cherry')) at(topBase + .84 * w, .46 * w, 'g/cherry'),
            ],
          ),
        ),
      );
    },
  );
}

class IceScreen extends StatefulWidget {
  const IceScreen({super.key});
  @override
  State<IceScreen> createState() => _IceState();
}

class _IceState extends GameState<IceScreen> {
  late List<String> _order;
  late List<String> _scoops;
  int _done = 1;
  String _miss = '';
  @override
  (String, String) get title => ('متجر المثلجات', 'Ice cream shop');
  @override
  int get rounds => const [3, 3, 4][level];
  @override
  List<String> get call => const ['حضر طلب القطة'];

  @override
  void start() {
    _order = coneOrder(level, r);
    // the balls of the order and at least one more to choose from
    final wanted = _order.where(scoops.contains).toList();
    _scoops = r.some([...wanted, ...r.some(scoops.where((x) => !wanted.contains(x)).toList(), max(1, 3 - wanted.length))], 9);
    _done = 1;
    _miss = '';
  }

  /// Only what is needed now is on the counter.
  List<String> get _tray {
    final now = _order[min(_done, _order.length - 1)];
    if (scoops.contains(now)) return _scoops;
    if (now == 'g/syrup' || now == 'g/berry') return const ['g/syrup', 'g/berry'];
    return const ['g/sprinkles', 'g/cherry'];
  }

  static const _names = {
    'g/pink': ('فراولة', 'Strawberry'),
    'g/green': ('فستق', 'Pistachio'),
    'g/yellow': ('فانيليا', 'Vanilla'),
    'g/cocoa': ('شوكولاتة', 'Chocolate'),
    'g/syrup': ('صوص الشوكولاتة', 'Chocolate sauce'),
    'g/berry': ('صوص الفراولة', 'Berry sauce'),
    'g/sprinkles': ('حلوى ملونة', 'Sprinkles'),
    'g/cherry': ('كرز', 'Cherry'),
  };

  void _add(String x) {
    if (_order[_done] != x) {
      _miss = x;
      return wrong();
    }
    app.sound.fx(Fx.drop);
    setState(() => _done++);
    if (_done < _order.length) return;
    setState(() => wait = true);
    later(700, () => right(next: start, pause: 1700));
  }

  @override
  Widget board(BuildContext context, App app) {
    final short = isShort(context), tray = _tray, balls = _order.where(scoops.contains).length;
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: _Customer(
            who: score.isEven ? 'g/cat' : 'g/panda',
            happy: _done == _order.length,
            wish: Cone(_order, balls: balls),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 6,
          child: _Shop(
            picture: 'g/shop',
            child: Cone(_order.take(_done).toList(), key: ValueKey(score), balls: balls),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: short ? 92 : 130,
          child: Row(
            children: [
              for (final x in tray)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Shake(
                      times: x == _miss ? wrongs : 0,
                      child: PicTile(picture: x, label: app.t(_names[x]!.$1, _names[x]!.$2), onTap: () => _add(x)),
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

class JuiceScreen extends StatefulWidget {
  const JuiceScreen({super.key});
  @override
  State<JuiceScreen> createState() => _JuiceState();
}

class _JuiceState extends GameState<JuiceScreen> {
  late Map<String, int> _order;
  late List<String> _tray;
  final _in = <String>[];
  String _miss = '';
  bool _mixing = false, _ready = false;
  @override
  (String, String) get title => ('عصير الفواكه', 'Juice bar');
  @override
  int get rounds => const [3, 3, 4][level];
  @override
  List<String> get call => const ['عد واخلط وقدم'];

  @override
  void start() {
    _order = juiceOrder(level, r);
    _tray = r.some([..._order.keys, ...r.some(fruits.where((x) => !_order.containsKey(x)).toList(), max(1, 4 - _order.length - (level == 0 ? 1 : 0)))], 9);
    _in.clear();
    _miss = '';
    _mixing = _ready = false;
  }

  int _have(String x) => _in.where((y) => y == x).length;
  bool get _full => _order.entries.every((e) => _have(e.key) == e.value);

  static const _names = {
    'g/strawberry': ('فراولة', 'Strawberry'),
    'g/banana': ('موز', 'Banana'),
    'g/apple': ('تفاح', 'Apple'),
    'g/grapes': ('عنب', 'Grapes'),
    'g/orange': ('برتقال', 'Orange'),
    'g/kiwi': ('كيوي', 'Kiwi'),
  };
  static const _numbers = ['واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة'];

  void _add(String x) {
    if (_have(x) >= (_order[x] ?? 0)) {
      _miss = x;
      return wrong();
    }
    app.sound.fx(Fx.drop);
    setState(() => _in.add(x));
    app.teacher.say([_numbers[_have(x) - 1]]);
  }

  void _mix() {
    app.sound.fx(Fx.splash);
    setState(() => _mixing = wait = true);
    later(700, () => app.sound.fx(Fx.splash));
    later(1500, () {
      setState(() {
        _mixing = false;
        _ready = true;
      });
      right(next: start, pause: 1800);
    });
  }

  @override
  Widget board(BuildContext context, App app) {
    final short = isShort(context),
        list = [
          for (final e in _order.entries)
            for (var i = 0; i < e.value; i++) (e.key, i),
        ];
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: _Customer(
            who: score.isOdd ? 'g/cat' : 'g/panda',
            happy: _ready,
            // the order in fruits: each one gets its colour when it is in the bowl
            wish: Squares(
              count: list.length,
              gap: 6,
              max: 78,
              item: (i) =>
                  AnimatedOpacity(duration: const Duration(milliseconds: 300), opacity: list[i].$2 < _have(list[i].$1) ? 1 : .32, child: Image.asset(img(list[i].$1))),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 5,
          child: _Shop(
            picture: 'g/bar',
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.elasticOut,
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: _ready
                  ? Image.asset(img('g/drink'), key: const ValueKey('drink'))
                  : Floaty(key: const ValueKey('bowl'), amount: 0, tilt: _mixing ? .12 : 0, period: const Duration(milliseconds: 260), child: _bowl()),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: short ? 92 : 130,
          child: _full
              ? Center(
                  child: Pulse(
                    on: !_mixing,
                    child: BigButton(
                      text: app.t(app.store.bg('اخلط العصير', 'اخلطي العصير'), 'Mix the juice'),
                      picture: 'n/ic-game-juice',
                      height: short ? 70 : 90,
                      onTap: _mix,
                    ),
                  ),
                )
              : Row(
                  children: [
                    for (final x in _tray)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Shake(
                            times: x == _miss ? wrongs : 0,
                            child: PicTile(picture: x, label: app.t(_names[x]!.$1, _names[x]!.$2), onTap: () => _add(x)),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _bowl() => AspectRatio(
    aspectRatio: 1.35,
    child: LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth, f = w * .23;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, x) in _in.indexed)
              Positioned(
                left: w * (.16 + .155 * (i % 4) + .06 * (i ~/ 4 % 2)),
                bottom: w * (.32 + .13 * (i ~/ 4)),
                width: f,
                height: f,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1, end: 0),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.bounceOut,
                  builder: (_, v, ch) => Transform.translate(
                    offset: Offset(0, -w * .5 * v),
                    child: Transform.rotate(angle: (i % 3 - 1) * .3, child: ch),
                  ),
                  child: Image.asset(img(x)),
                ),
              ),
            Positioned(left: w * .1, right: w * .1, bottom: 0, child: Image.asset(img('g/bowl'))),
          ],
        );
      },
    ),
  );
}
