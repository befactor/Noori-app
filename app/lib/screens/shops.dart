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

/// The finished order goes up to the customer when it is [given].
class _Served extends StatelessWidget {
  const _Served({super.key, required this.given, required this.child});
  final bool given;
  final Widget child;
  @override
  Widget build(BuildContext context) => AnimatedSlide(
    offset: given ? const Offset(-.2, -1.1) : Offset.zero,
    duration: Duration(milliseconds: given ? 620 : 0),
    curve: Curves.easeInOut,
    child: AnimatedOpacity(
      opacity: given ? 0 : 1,
      duration: Duration(milliseconds: given ? 620 : 0),
      curve: Curves.easeInExpo,
      child: child,
    ),
  );
}

/// The last step of an order: one big button that gives it to the customer, with a picture of what and of whom.
class GiveButton extends StatelessWidget {
  const GiveButton({super.key, required this.text, required this.what, required this.who, required this.onTap});
  final String text, who;
  final Widget what;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final w = App.of(context).world, h = isShort(context) ? 80.0 : 104.0;
    return Center(
      child: Pulse(
        child: Press(
          label: text,
          onTap: onTap,
          child: Container(
            height: h,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: w.acc,
              borderRadius: BorderRadius.circular(h * .36),
              border: Border.all(color: goldLine, width: 4),
              boxShadow: [BoxShadow(color: ink.withValues(alpha: .22), blurRadius: 12, offset: const Offset(0, 6))],
            ),
            child: Row(
              children: [
                SizedBox(width: h * .6, child: what),
                const SizedBox(width: 10),
                Expanded(
                  child: FitText(text, lines: 1, max: h * .38, min: 14, style: (z) => disp(z, h: 1.25)),
                ),
                const SizedBox(width: 10),
                Image.asset(img(who), width: h * .72),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
      border: Border.all(color: goldLine, width: 4),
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
  @override
  String get place => 'sc-city';
  late List<String> _order;
  late List<String> _scoops;
  int _done = 1;
  String _miss = '', _who = 'g/cat';
  bool _given = false;
  @override
  (String, String) get title => ('متجر المثلجات', 'Ice cream shop');
  @override
  int get rounds => const [3, 3, 4][tier];
  @override
  List<String> get call => const ['حضر طلب القطة'];

  @override
  void start() {
    _order = coneOrder(level, r);
    // the balls of the order and at least one more to choose from
    final wanted = _order.where(scoops.contains).toList();
    _scoops = r.some([...wanted, ...r.some(scoops.where((x) => !wanted.contains(x)).toList(), max(0, rule('iceO', level) - wanted.length))], 9);
    _done = 1;
    _miss = '';
    _given = false;
    _who = score.isEven ? 'g/cat' : 'g/panda';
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
  }

  void _give() {
    setState(() => _given = true);
    right(next: start, pause: 1700);
  }

  @override
  Widget board(BuildContext context, App app) {
    final short = isShort(context), tray = _tray, balls = _order.where(scoops.contains).length;
    final ready = _done == _order.length;
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: _Customer(
            who: _who,
            happy: _given,
            wish: Cone(_order, balls: balls),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 6,
          child: _Shop(
            picture: 'g/shop',
            child: _Served(
              given: _given,
              child: Cone(_order.take(_done).toList(), key: ObjectKey(_order), balls: balls),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: short ? 92 : 130,
          child: _given
              ? null
              : ready
              ? GiveButton(
                  text: app.t(app.store.bg('قدم الطلب', 'قدمي الطلب'), 'Give it'),
                  what: Cone(_order, balls: balls),
                  who: _who,
                  onTap: _give,
                )
              : Row(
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
  @override
  String get place => 'sc-farm';
  late Map<String, int> _order;
  late List<String> _tray;
  final _in = <String>[];
  String _miss = '', _who = 'g/panda';
  bool _mixing = false, _ready = false, _given = false;
  @override
  (String, String) get title => ('عصير الفواكه', 'Juice bar');
  @override
  int get rounds => const [3, 3, 4][tier];
  @override
  List<String> get call => const ['عد واخلط وقدم'];

  @override
  void start() {
    _order = juiceOrder(level, r);
    _tray = r.some([..._order.keys, ...r.some(fruits.where((x) => !_order.containsKey(x)).toList(), max(0, rule('juiO', level) - _order.length))], 9);
    _in.clear();
    _miss = '';
    _mixing = _ready = _given = false;
    _who = score.isOdd ? 'g/cat' : 'g/panda';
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
        _mixing = wait = false;
        _ready = true;
      });
      app.sound.fx(Fx.pop);
    });
  }

  void _give() {
    setState(() => _given = true);
    right(next: start, pause: 1700);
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
            who: _who,
            happy: _given,
            // the order in fruits: each one gets its colour when it is in the blender
            wish: Squares(
              count: list.length,
              gap: 6,
              max: 78,
              item: (i) => AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: list[i].$2 < _have(list[i].$1) ? 1 : .32,
                child: Image.asset(img(list[i].$1)),
              ),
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
                  ? _Served(key: const ValueKey('drink'), given: _given, child: Image.asset(img('g/drink')))
                  : Blender(_in, key: ValueKey('blender$score'), mixing: _mixing),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: short ? 92 : 130,
          child: _given
              ? null
              : _ready
              ? GiveButton(text: app.t(app.store.bg('قدم العصير', 'قدمي العصير'), 'Give the juice'), what: Image.asset(img('g/drink')), who: _who, onTap: _give)
              : _full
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
                          padding: EdgeInsets.symmetric(horizontal: _tray.length > 4 ? 2 : 5),
                          child: Shake(
                            times: x == _miss ? wrongs : 0,
                            child: PicTile(picture: x, pad: _tray.length > 4 ? 1 : 12, label: app.t(_names[x]!.$1, _names[x]!.$2), onTap: () => _add(x)),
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

/// The blender of the juice bar: the fruit falls into the glass jar, whirls, and turns into juice.
class Blender extends StatefulWidget {
  const Blender(this.fruit, {super.key, required this.mixing});
  final List<String> fruit;
  final bool mixing;
  @override
  State<Blender> createState() => _BlenderState();
}

class _BlenderState extends State<Blender> with SingleTickerProviderStateMixin {
  static const juice = {
    'g/strawberry': Color(0xFFF2566B),
    'g/banana': Color(0xFFFFD95A),
    'g/apple': Color(0xFFF07A5F),
    'g/grapes': Color(0xFF9B62C9),
    'g/orange': Color(0xFFFF9D2E),
    'g/kiwi': Color(0xFF8CCB45),
  };
  late final _mix = AnimationController(vsync: this, duration: const Duration(milliseconds: 1450));

  @override
  void didUpdateWidget(Blender old) {
    super.didUpdateWidget(old);
    if (widget.mixing && !old.mixing) _mix.forward(from: 0);
    if (!widget.mixing && old.mixing) _mix.reset();
  }

  @override
  void dispose() {
    _mix.dispose();
    super.dispose();
  }

  Color get _color {
    if (widget.fruit.isEmpty) return juice.values.first;
    double sum(double Function(Color) f) => widget.fruit.map((x) => f(juice[x]!)).reduce((a, b) => a + b) / widget.fruit.length;
    return Color.from(alpha: 1, red: sum((c) => c.r), green: sum((c) => c.g), blue: sum((c) => c.b));
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: .86,
    child: LayoutBuilder(
      builder: (_, c) => AnimatedBuilder(
        animation: _mix,
        builder: (_, _) {
          final w = c.maxWidth, h = c.maxHeight, v = _mix.value, on = widget.mixing;
          final jarW = w * .66, jarH = h * .7, f = jarW * .37, left = (w - jarW) / 2;
          final shake = on && v < 1 ? sin(v * 190) * w * .008 : 0.0;
          BoxDecoration red(double r) => BoxDecoration(
            borderRadius: BorderRadius.circular(r),
            gradient: const LinearGradient(colors: [Color(0xFFDD4A64), Color(0xFFFFAEA4), Color(0xFFFF6881), Color(0xFFD93862)], stops: [0, .24, .6, 1]),
            boxShadow: const [BoxShadow(color: Color(0xFF9B274A), offset: Offset(0, 5))],
          );
          return Transform.translate(
            offset: Offset(shake, 0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // the handle
                Positioned(
                  left: left + jarW - w * .04,
                  top: h * .2,
                  width: w * .17,
                  height: h * .33,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF59CABD), width: w * .05),
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(w * .12), left: Radius.circular(w * .06)),
                    ),
                  ),
                ),
                // the motor with its button
                Positioned(
                  left: w * .14,
                  right: w * .14,
                  bottom: h * .015,
                  height: h * .27,
                  child: Container(
                    decoration: red(w * .1),
                    alignment: Alignment.center,
                    child: Container(
                      width: h * .14,
                      height: h * .14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: goldLine, width: 4),
                        color: on ? const Color(0xFFFFD544) : const Color(0xFF1FB9AE),
                        boxShadow: on ? const [BoxShadow(color: Color(0xFFFFF597), blurRadius: 14)] : null,
                      ),
                    ),
                  ),
                ),
                // the glass jar
                Positioned(
                  left: left,
                  top: h * .05,
                  width: jarW,
                  height: jarH,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xE6D5F6FF),
                      border: Border.all(color: goldLine, width: 4),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(w * .05), bottom: Radius.circular(w * .13)),
                      boxShadow: const [BoxShadow(color: Color(0xFF65C4D9), offset: Offset(0, 3))],
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // juice rises while the fruit gets smaller
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: jarH * .74 * Curves.easeOut.transform(v),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _color,
                              border: Border(top: BorderSide(color: Color.lerp(_color, Colors.white, .55)!, width: 5)),
                            ),
                          ),
                        ),
                        if (on)
                          for (var i = 0; i < 12; i++)
                            Positioned(
                              left: jarW * (.44 + .36 * sin(i * 2.1 + v * 26)),
                              bottom: jarH * (.06 + .5 * v * ((i * .37 + v * 3) % 1)),
                              width: jarW * .07,
                              height: jarW * .07,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: juice[widget.fruit[i % widget.fruit.length]]!.withValues(alpha: 1 - v * .5),
                                ),
                              ),
                            ),
                        for (final (i, x) in widget.fruit.indexed)
                          if (v < .72)
                            Positioned(
                              left: on ? jarW * (.3 + .3 * sin(i * 1.7 + v * 24)) : jarW * (const [.04, .5, .27, .05, .52, .28][i % 6]),
                              bottom: on ? jarH * (.05 + .3 * ((i * .31 + v * 2) % 1)) : jarH * (.02 + .155 * (i - i % 3) / 3 * 1.5 + (i % 3 == 2 ? .15 : 0)),
                              width: f,
                              height: f,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 1, end: 0),
                                duration: const Duration(milliseconds: 460),
                                curve: Curves.bounceOut,
                                builder: (_, d, ch) => Transform.translate(
                                  offset: Offset(0, -jarH * .8 * d),
                                  child: Transform.rotate(
                                    angle: on ? v * 20 + i : (i % 3 - 1) * .25,
                                    child: Transform.scale(scale: on ? (1 - v * 1.25).clamp(.1, 1) : 1, child: ch),
                                  ),
                                ),
                                child: Image.asset(img(x)),
                              ),
                            ),
                        // a shine on the glass
                        Positioned(
                          right: jarW * .1,
                          top: jarH * .08,
                          width: jarW * .07,
                          height: jarH * .55,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: const Color(0xAAFFFFFF), borderRadius: BorderRadius.circular(9)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // the lid
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  left: left - w * .02,
                  width: jarW + w * .04,
                  top: on ? 0 : -h * .06,
                  height: h * .075,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: on ? 1 : 0,
                    child: DecoratedBox(decoration: red(w * .04)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
