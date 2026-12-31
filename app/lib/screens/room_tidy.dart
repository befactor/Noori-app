import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/room.dart';
import '../core/theme.dart';
import '../widgets/doll.dart';
import 'room_base.dart';

class TidyScreen extends StatefulWidget {
  const TidyScreen({super.key});
  @override
  State<TidyScreen> createState() => _TidyState();
}

/// Each thing goes to its own place on the wardrobe itself, and the toys into the toy box.
class _TidyState extends PlayState<TidyScreen> {
  /// The place of every kind of clothes.
  static const _homes = {'rail': 'dupkaoy', 'shelf': 'bwft', 'dr1': 'h', 'dr2': 'ncel', 'low': 'sg'};

  /// The places in parts of a hundred of the picture of the wardrobe: left, top, width, height.
  static const _zones = {
    'rail': Rect.fromLTWH(23, 18, 30, 44),
    'shelf': Rect.fromLTWH(54, 10, 23, 62),
    'dr1': Rect.fromLTWH(22, 74, 28, 15),
    'dr2': Rect.fromLTWH(50, 74, 28, 15),
    'low': Rect.fromLTWH(23, 56, 30, 18),
  };
  static const _toys = [
    ('r/ty-ball', 'الكرة', 'The ball'),
    ('r/dy-teddy', 'الدب', 'The teddy'),
    ('r/ty-car', 'السيارة', 'The car'),
    ('r/ty-blocks', 'المكعبات', 'The blocks'),
    ('r/ty-train', 'القطار', 'The train'),
    ('r/ty-dino', 'الديناصور', 'The dinosaur'),
    ('r/ty-bunny', 'الأرنب', 'The bunny'),
    ('r/ty-rocket', 'الصاروخ', 'The rocket'),
  ];
  late List<String> _list;
  final _in = <String, List<String>>{};
  String? _new, _hint;

  @override
  String get id => 'closet';
  @override
  String? get line => 'closet';
  @override
  int get time => 1;
  @override
  String get title => t('أرتب الخزانة والألعاب', 'Tidy the wardrobe and toys');

  @override
  void init() {
    _in.clear();
    _new = _hint = null;
    final n = room.times('closet'), on = room.on;
    final clothes = boy
        ? ['Bt3', 'Bb3', 'Bs3', 'Bt5', 'Bs4']
        : [
            for (final e in on.entries)
              if (!'ruy'.contains(e.key)) '${e.key}${e.value}',
          ].take(5).toList();
    if (!boy) {
      for (final x in const ['d1', 'h3', 'b2', 'n1', 's1', 'k4', 'b3', 'h2', 'c1']) {
        if (clothes.length < 6 && !clothes.contains(x) && !clothes.any((y) => _zone(y) == _zone(x) && _zone(x) != 'rail')) clothes.add(x);
      }
    }
    final toys = [for (var i = 0; i < _toys.length; i++) i]..sort((a, b) => ((a * 7 + n * 3) % 8).compareTo((b * 7 + n * 3) % 8));
    // two pieces of clothing, then a toy
    final box = [for (final i in toys.take(3)) '!$i'];
    _list = [];
    while (clothes.isNotEmpty || box.isNotEmpty) {
      for (var i = 0; i < 2 && clothes.isNotEmpty; i++) {
        _list.add(clothes.removeAt(0));
      }
      if (box.isNotEmpty) _list.add(box.removeAt(0));
    }
  }

  String _zone(String x) => switch (x[0]) {
    '!' => 'box',
    // his tops with a hanger, his trousers on the shelf
    'B' => const {'t': 'rail', 'b': 'shelf', 's': 'low', 'h': 'dr1'}[x[1]]!,
    _ => _homes.entries.firstWhere((e) => e.value.contains(x[0])).key,
  };
  Widget _pic(String x) => x[0] == '!' ? Image.asset(img(_toys[int.parse(x.substring(1))].$1), fit: BoxFit.contain) : Piece(x);
  String _name(String x) {
    if (x[0] != '!') return pieceName(x, app.store.isAr);
    final y = _toys[int.parse(x.substring(1))];
    return t(y.$2, y.$3);
  }

  List<String> get _rest => [
    for (final x in _list)
      if (!_in.values.any((l) => l.contains(x))) x,
  ];

  // ---- places ----

  Rect _closet(Size z) {
    final w = over ? min(z.width * .86, z.height - 216) : min(z.width * .98, z.height - 74);
    // on a high screen it stands lower, with the toy box in front of it
    return Rect.fromLTWH((z.width - w) / 2, over ? 40 : 46 + max(0, (z.height - 46 - w - _boxSize(z).height * .8) / 2), w, w);
  }

  Size _boxSize(Size z) {
    final free = z.height - 46 - min(z.width * .98, z.height - 74), w = min(z.width * (over ? .36 : .5), max(z.height * .27, free));
    return Size(w, w * .78);
  }

  Rect _box(Size z) {
    final Size(width: w, height: h) = _boxSize(z);
    return Rect.fromLTWH(z.width * .99 - w, over ? _closet(z).bottom - h * .9 : z.height - h - 2, w, h);
  }

  Rect _place(String zone, Size z) {
    if (zone == 'box') return _box(z);
    final c = _closet(z), k = c.width / 100, r = _zones[zone]!;
    return Rect.fromLTWH(c.left + r.left * k, c.top + r.top * k, r.width * k, r.height * k);
  }

  @override
  Offset aim(String thing, Size z) => _place(_zone(thing), z).center;
  @override
  double landing(String thing) => .7;
  @override
  bool lands(String thing, Offset at, Size z) {
    final zone = _zone(thing);
    if (_place(zone, z).inflate(28).contains(at)) return true;
    // another place: it goes back, and the right place lights up
    if (_closet(z).contains(at) || _box(z).contains(at)) {
      setState(() => _hint = zone);
      later(1500, () => setState(() => _hint = null));
    }
    return false;
  }

  @override
  void use(String thing, Offset at) {
    if (_in.values.any((l) => l.contains(thing))) return;
    cheer(_place(_zone(thing), sceneSize).center);
    setState(() {
      (_in[_zone(thing)] ??= []).add(thing);
      _new = thing;
      _hint = null;
    });
    final n = _list.length - _rest.length;
    talk([t('أحسنت!', 'Well done!'), t('مكانها صحيح!', 'That is the right place!'), t('ما شاء الله، غرفة مرتبة!', 'Masha Allah, a tidy room!')][n % 3]);
    if (_rest.isNotEmpty) return;
    later(800, () {
      // what she had on is in the wardrobe now
      if (!boy) room.on = {'y': '1', if (room.on['r'] != null) 'r': room.on['r']!};
      win();
    });
  }

  @override
  String get says => over
      ? t('كل شيء في مكانه. ما أجمل الترتيب!', 'Everything is in its place. How lovely!')
      : g('الثياب إلى الخزانة، والألعاب إلى الصندوق', 'الثياب إلى الخزانة، والألعاب إلى الصندوق', 'Clothes to the wardrobe, toys to the box');
  @override
  String get praise => t('رتبت الثياب والألعاب. النظافة من الإيمان', 'You tidied the clothes and the toys');
  @override
  Widget get corner => counter(_list.length - _rest.length, _list.length, icon: 'r/hb-toys');

  // ---- the scene ----

  @override
  Widget get background => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF6BFA2), Color(0xFFF2B497), Color(0xFFC98A5B), Color(0xFFDDA06E)],
        stops: [0, .8, .8, 1],
      ),
    ),
  );

  /// Where a thing lies in its place, in parts of the wardrobe (or of the toy box): left, top, width, height.
  static Rect _lie(String zone, int i, int n) => switch (zone) {
    'rail' => Rect.fromLTWH(
      21 +
          i *
              (n > 4
                  ? 2.6
                  : n > 2
                  ? 4
                  : 7),
      21.5,
      24,
      37,
    ),
    'shelf' => Rect.fromLTWH(i.isOdd ? 64.5 : 53, const [11.0, 11.0, 27.0, 27.0, 42.5, 42.5][i % 6], 14.5, 14.5),
    'low' => Rect.fromLTWH(24 + i * 12, 58, 15, 15),
    'dr1' => Rect.fromLTWH(25 + i * 8, 70, 12, 12),
    'dr2' => Rect.fromLTWH(54 + i * 7, 71, 10, 10),
    _ => Rect.fromLTWH(12 + i * 22, i.isOdd ? 0 : 8, 36, 46),
  };

  List<Widget> _inside(String zone, double k, [double ky = 0]) {
    final l = _in[zone] ?? const [];
    return [
      for (final (i, x) in l.indexed)
        () {
          final r = _lie(zone, i, l.length);
          final rail = zone == 'rail', pic = _pic(x);
          return Positioned(
            left: r.left * k,
            top: r.top * (ky == 0 ? k : ky),
            width: r.width * k,
            height: r.height * (ky == 0 ? k : ky),
            child: TweenAnimationBuilder<double>(
              key: ValueKey(x),
              tween: Tween(begin: x == _new ? .3 : 1, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              builder: (_, v, c) => Transform.scale(scale: v, alignment: rail ? Alignment.topCenter : Alignment.center, child: c),
              child: rail
                  ? Stack(
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: _Hung(pic, 'dupyo'.contains(x[0]))),
                        Positioned(top: -k * 1.6, child: _Hook(k * 3)),
                      ],
                    )
                  : pic,
            ),
          );
        }(),
    ];
  }

  Widget _glow(Rect r) => Positioned.fromRect(
    rect: r,
    child: const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0x33FFE27A),
          borderRadius: BorderRadius.all(Radius.circular(14)),
          border: Border.fromBorderSide(BorderSide(color: Color(0xFFFFC23D), width: 5)),
          boxShadow: [BoxShadow(color: Color(0x77FFE27A), blurRadius: 18)],
        ),
      ),
    ),
  );

  @override
  List<Widget> stage(Size z) {
    final c = _closet(z), k = c.width / 100, picture = boy ? 'r/bo-closet' : 'r/gr-closet', b = _box(z), lit = held == null ? _hint : _zone(held!);
    Widget drawer(String zone, double left) {
      final open = (_in[zone] ?? const []).isNotEmpty;
      // the front of the drawer is cut from the same picture and comes forward when something lies in it
      return AnimatedPositioned(
        duration: const Duration(milliseconds: 300),
        left: left * k,
        top: (open ? 80.2 : 76.2) * k,
        width: 28 * k,
        height: 11.6 * k,
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: open ? const [BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 6))] : null,
          ),
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: c.width,
              maxHeight: c.width,
              child: Transform.translate(
                offset: Offset(-left * k, -76.2 * k),
                child: Image.asset(img(picture), width: c.width, height: c.width, fit: BoxFit.fill),
              ),
            ),
          ),
        ),
      );
    }

    return [
      Positioned.fromRect(
        rect: c,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) =>
                    const RadialGradient(radius: .74, colors: [Colors.white, Colors.white, Color(0x00FFFFFF)], stops: [0, .93, 1]).createShader(r),
                child: Image.asset(img(picture), fit: BoxFit.fill, gaplessPlayback: true),
              ),
            ),
            ..._inside('rail', k),
            ..._inside('shelf', k),
            ..._inside('low', k),
            for (final (zone, left) in const [('dr1', 22.0), ('dr2', 50.0)]) ...[
              if ((_in[zone] ?? const []).isNotEmpty)
                Positioned(
                  left: (left + .3) * k,
                  top: 75.5 * k,
                  width: 27.4 * k,
                  height: 12 * k,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: boy ? const Color(0xFF3F6B80) : const Color(0xFF6D5570), borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ..._inside(zone, k),
              if ((_in[zone] ?? const []).isNotEmpty) drawer(zone, left),
            ],
          ],
        ),
      ),
      Positioned.fromRect(
        rect: b,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: Image.asset(img('r/ty-box'), fit: BoxFit.fill)),
            // the toys stand in the box, behind its front
            ..._inside('box', b.width / 100, b.height / 100),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: b.height * .42,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.bottomCenter,
                  maxHeight: b.height,
                  child: Image.asset(img('r/ty-box'), width: b.width, height: b.height, fit: BoxFit.fill),
                ),
              ),
            ),
          ],
        ),
      ),
      if (lit != null && !over) _glow(_place(lit, z)),
    ];
  }

  @override
  List<Thing> get things => [for (final x in _rest.take(4)) Thing(x, child: _pic(x), label: _name(x))];
}

/// A piece on a hanger. Long ones are as long as their place, which makes the square of their picture wider than it.
class _Hung extends StatelessWidget {
  const _Hung(this.child, this.long);
  final Widget child;
  final bool long;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final s = long ? c.maxHeight : c.maxWidth * 1.12;
      return OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: 0,
        minHeight: 0,
        maxWidth: s,
        maxHeight: s,
        child: SizedBox.square(dimension: s, child: child),
      );
    },
  );
}

class _Hook extends StatelessWidget {
  const _Hook(this.size);
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.vertical(top: Radius.circular(size)),
      border: Border.all(color: const Color(0xFF8B8590), width: 2),
    ),
  );
}
