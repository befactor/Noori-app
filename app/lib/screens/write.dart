import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/sheets.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';

/// The board is [_w] wide and high for the ink, whatever its size on the screen.
const _w = 600.0, _pen = 40.0, _near = 120.0, _edge = 44.0;
const _green = Color(0xFF43A047), _red = Color(0xFFE53935), _yellow = Color(0xFFFFD15C), _blue = Color(0xFF4F9DF0);

/// One letter as large as the board allows: its real ink is measured, so that a letter with a tail stays whole.
class BigLetter {
  BigLetter._(this.fill, this.fat, this.at);
  final TextPainter fill, fat;
  final Offset at;

  static TextPainter _text(String s, double z, Paint? p) => TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(fontFamily: body, fontWeight: FontWeight.w600, fontSize: z, color: p == null ? const Color(0xFF000000) : null, foreground: p),
    ),
    textDirection: RegExp('[ء-ي]').hasMatch(s) ? TextDirection.rtl : TextDirection.ltr,
    maxLines: 1,
  )..layout();

  static Future<BigLetter> of(String s) async {
    const z = 150.0, side = 600;
    final p = _text(s, z, null), rec = ui.PictureRecorder();
    p.paint(Canvas(rec), Offset((side - p.width) / 2, (side - p.height) / 2));
    final px = await _pixels(rec.endRecording(), side);
    var l = side, t = side, r = 0, b = 0;
    for (var y = 0; y < side; y++) {
      for (var x = 0; x < side; x++) {
        if (px[(y * side + x) * 4 + 3] < 128) continue;
        l = min(l, x);
        r = max(r, x + 1);
        t = min(t, y);
        b = max(b, y + 1);
      }
    }
    if (r <= l) (l, t, r, b) = (side ~/ 2 - 40, side ~/ 2 - 40, side ~/ 2 + 40, side ~/ 2 + 40);
    // small letters such as the dal do not grow without end: the pen would be thin beside them
    final k = min(3.4, min(450 / (r - l), 450 / (b - t)));
    final dx = (l + r) / 2 - (side - p.width) / 2, dy = (t + b) / 2 - (side - p.height) / 2;
    p.dispose();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _edge
      ..strokeJoin = StrokeJoin.round;
    return BigLetter._(_text(s, z * k, null), _text(s, z * k, edge), Offset(_w / 2 - dx * k, _w / 2 - dy * k));
  }

  void paint(Canvas c, {bool wide = false}) {
    fill.paint(c, at);
    if (wide) fat.paint(c, at);
  }

  void dispose() {
    fill.dispose();
    fat.dispose();
  }
}

Future<Uint8List> _pixels(ui.Picture p, int side) async {
  final im = await p.toImage(side, side);
  p.dispose();
  final b = (await im.toByteData())!.buffer.asUint8List();
  im.dispose();
  return b;
}

void _ink(Canvas c, List<List<Offset>> strokes, Color color, double width, [BlendMode mode = BlendMode.srcOver]) {
  final line = Paint()
    ..color = color
    ..blendMode = mode
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final dot = Paint()
    ..color = color
    ..blendMode = mode;
  for (final s in strokes) {
    if (s.length == 1) {
      c.drawCircle(s.first, width / 2, dot);
    } else {
      c.drawPath(Path()..addPolygon(s, false), line);
    }
  }
}

/// Places on the letter itself, for tests that write it.
@visibleForTesting
Future<List<Offset>> inkOf(BigLetter l) async {
  const side = 200, step = 6;
  final rec = ui.PictureRecorder();
  l.paint(Canvas(rec)..scale(side / _w));
  final px = await _pixels(rec.endRecording(), side);
  return [
    for (var y = 0; y < side; y += step)
      for (var x = 0; x < side; x += step)
        if (px[(y * side + x) * 4 + 3] > 128) Offset(x * _w / side, y * _w / side),
  ];
}

/// How much of the letter is written, and how much of the ink is outside it, in percent.
Future<(int, int)> gradeWriting(BigLetter letter, List<List<Offset>> strokes) async {
  const side = 200;
  Future<Uint8List> shot(void Function(Canvas) draw) {
    final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(side / _w);
    draw(c);
    return _pixels(rec.endRecording(), side);
  }

  const black = Color(0xFF000000);
  final mask = await shot(letter.paint), fat = await shot((c) => letter.paint(c, wide: true));
  final ink = await shot((c) => _ink(c, strokes, black, _pen)), near = await shot((c) => _ink(c, strokes, black, _near));
  var all = 0, done = 0, inside = 0, out = 0;
  for (var i = 3; i < mask.length; i += 4) {
    if (mask[i] > 128) {
      all++;
      if (near[i] > 128) done++;
    }
    if (ink[i] > 128) fat[i] > 128 ? inside++ : out++;
  }
  return (all == 0 ? 0 : (done / all * 100).round(), inside + out == 0 ? 0 : (out / (inside + out) * 100).round());
}

/// The child writes one letter or number with a finger over the big pale one. The ink goes wherever the finger goes;
/// the check then shows green on the letter, red outside it and yellow where it is still missing.
class WriteBoard extends StatefulWidget {
  const WriteBoard({super.key, required this.kind, required this.page, required this.onPage, this.under});
  final String kind;
  final int page;
  final ValueChanged<int> onPage;

  /// Kept painted behind the board: the page that is printed.
  final Widget? under;
  @override
  State<WriteBoard> createState() => _WriteBoardState();
}

class _WriteBoardState extends State<WriteBoard> {
  late final App _app = App.read(context);
  BigLetter? _letter;
  var _strokes = <List<Offset>>[];
  int? _finger;
  bool _checked = false, _right = false, _busy = false;
  String _msg = '';
  Timer? _next;

  String get _text {
    final c = sheetLetters[widget.kind]![widget.page];
    return widget.kind == 'en' ? '$c ${c.toLowerCase()}' : c;
  }

  List<String> get _name => [?sheetNames[widget.kind]?[widget.page]];

  /// An Arabic letter is said by its name also when the app is in English.
  Future<void> _sayName() => _app.teacher.say(_name, always: widget.kind == 'ar');
  bool get _heard => _name.isNotEmpty && _app.teacher.hears(_name.first, always: widget.kind == 'ar');

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sayName();
    });
  }

  Future<void> _load() async {
    final l = await BigLetter.of(_text);
    if (!mounted) return l.dispose();
    setState(() => _letter = l);
  }

  @override
  void dispose() {
    _next?.cancel();
    _app.sound.stop();
    _letter?.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent e, double k) {
    if (_finger != null || _right || _busy) return;
    _finger = e.pointer;
    setState(() {
      // what was right or wrong is no longer shown once the child goes on
      _checked = false;
      _msg = '';
      _strokes.add([e.localPosition * k]);
    });
  }

  void _move(PointerMoveEvent e, double k) {
    if (e.pointer != _finger || _strokes.isEmpty) return;
    final p = e.localPosition * k;
    if ((p - _strokes.last.last).distance < 2) return;
    setState(() => _strokes.last.add(p));
  }

  void _up(PointerEvent e) {
    if (e.pointer == _finger) _finger = null;
  }

  void _clear() {
    _app.sound.fx(Fx.drop);
    setState(() {
      _strokes = [];
      _checked = false;
      _msg = '';
    });
  }

  Future<void> _check() async {
    final t = _app.t, l = _letter;
    if (_busy || _right) return;
    if (_strokes.isEmpty) {
      setState(() => _msg = t('اكتب بإصبعك أولا', 'Write with your finger first'));
      _app.teacher.say(['اكتب بإصبعك أولا']);
      return;
    }
    if (l == null) return;
    _busy = true;
    _finger = null;
    final (done, out) = await gradeWriting(l, _strokes);
    _busy = false;
    if (!mounted) return;
    final missing = done < 72, outside = out > 28;
    setState(() {
      _checked = true;
      _right = !missing && !outside;
      _msg = _right
          ? t('كتابة صحيحة، أحسنت', 'Correct, well done')
          : missing && outside
          ? t('الأحمر خرج عن الحرف، والأصفر لم تكتبه بعد', 'Red went outside, yellow is still missing')
          : missing
          ? t('الأصفر لم تكتبه بعد، أكمل', 'Yellow is still missing, keep going')
          : t('الأحمر خرج عن الحرف، امسح واكتب من جديد', 'Red went outside, clear and write again');
    });
    if (!_right) {
      _app.sound.fx(Fx.no);
      _app.teacher.tryAgain();
      return;
    }
    HapticFeedback.mediumImpact();
    _app.sound.fx(Fx.clap);
    await Future.wait([_said(), _pause(3400)]);
    if (mounted) _go(widget.page + 1);
  }

  Future<void> _said() async {
    await _sayName();
    if (mounted) await _app.teacher.praise();
  }

  void _go(int p) => widget.onPage(p % sheetLetters[widget.kind]!.length);

  /// The picture and the word of this letter, or as many balls as the number, and a button to hear its name.
  Widget _card(App app, bool short) {
    final n = widget.page, balls = widget.kind == 'num';
    final (pic, word) = balls ? (n == 0 ? '' : 'r/ty-ball', app.store.isAr ? _name.first : '') : app.content.letters[widget.kind]![n];
    final h = short ? 62.0 : 96.0;
    return Container(
      height: h,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFF0C7), Colors.white, Color(0xFFFFF0C7)]),
        border: Border.all(color: goldLine, width: 2),
        borderRadius: BorderRadius.circular(h * .3),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          if (pic.isNotEmpty)
            Expanded(
              flex: balls && n > 1 ? 5 : 3,
              child: balls
                  ? FittedBox(
                      child: Column(
                        children: [
                          // up to five in a row
                          for (var i = 0; i < n; i += 5) Row(children: [for (var k = i; k < min(n, i + 5); k++) Image.asset(img(pic), width: 40, height: 40)]),
                        ],
                      ),
                    )
                  : Image.asset(img(pic)),
            ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: FitText(
              word.isEmpty ? (balls ? app.store.num(n) : _text) : word,
              lines: 1,
              max: short ? 30 : 42,
              min: 12,
              dir: widget.kind == 'en' ? TextDirection.ltr : null,
              style: (z) => disp(z, h: 1.3),
            ),
          ),
          if (_heard) ...[
            const SizedBox(width: 8),
            Press(
              label: app.t('اسمع', 'Listen'),
              onTap: _sayName,
              child: Container(
                height: h - 14,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFCAF3EB),
                  border: Border.all(color: const Color(0xFF76C8BC)),
                  borderRadius: BorderRadius.circular(h * .26),
                ),
                child: Row(
                  children: [
                    Image.asset(img('r/ui-ear'), width: short ? 30 : 42),
                    const SizedBox(width: 6),
                    Text(app.t('اسمع', 'Listen'), style: disp(short ? 19 : 24, h: 1.25)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pause(int ms) {
    final c = Completer<void>();
    _next = Timer(Duration(milliseconds: ms), c.complete);
    return c.future;
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), p = widget.page;
    final z = short ? 54.0 : 66.0;
    final board = AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (_, c) {
          final k = _w / c.maxWidth;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (widget.under != null)
                ExcludeSemantics(
                  child: IgnorePointer(child: FittedBox(child: widget.under)),
                ),
              Listener(
                key: const ValueKey('write'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) => _down(e, k),
                onPointerMove: (e) => _move(e, k),
                onPointerUp: _up,
                onPointerCancel: _up,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(color: Color(0xFFC57146), spreadRadius: 4, offset: Offset(0, 3)),
                      BoxShadow(color: goldLine, spreadRadius: 4),
                    ],
                  ),
                  child: Semantics(
                    label: t('اكتب فوق $_text', 'Write over $_text'),
                    child: CustomPaint(painter: _Board(this), size: Size.infinite),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    final hint = _msg.isEmpty ? t('اكتب بإصبعك فوق الشكل الباهت', 'Write with your finger over the pale shape') : _msg;
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(color: const Color(0xCF20305A), borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 7),
          height: short ? 34 : 46,
          child: FitText(
            hint,
            lines: 1,
            max: 22,
            min: 11,
            style: (z) => disp(z, w: FontWeight.w600, h: 1.3, color: _right ? const Color(0xFFC9F7D2) : (_checked ? const Color(0xFFFFD0CC) : Colors.white)),
          ),
        ),
        SizedBox(height: short ? 6 : 10),
        Row(
          children: [
            Arrow(next: false, size: z, onTap: p == 0 ? null : () => _go(p - 1)),
            const SizedBox(width: 8),
            RoundPic(picture: 'r/ui-eraser', size: z - 4, label: t('امسح', 'Clear'), onTap: _strokes.isEmpty || _right ? null : _clear),
            const SizedBox(width: 8),
            Expanded(
              child: BigButton(text: t('صحح', 'Check'), height: short ? 58 : 74, color: _right ? Colors.white : null, onTap: _right ? null : _check),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BigButton(text: t('التالي', 'Next'), height: short ? 58 : 74, color: _right ? null : Colors.white, onTap: () => _go(p + 1)),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (_, c) => c.maxWidth > c.maxHeight * 1.25
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  board,
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [_card(app, false), const SizedBox(height: 18), controls]),
                  ),
                ],
              ),
            )
          : Padding(
              padding: EdgeInsets.fromLTRB(14, 6, 14, short ? 8 : 14),
              child: Column(
                children: [
                  _card(app, short),
                  SizedBox(height: short ? 8 : 12),
                  Expanded(child: Center(child: board)),
                  SizedBox(height: short ? 10 : 16),
                  controls,
                ],
              ),
            ),
    );
  }
}

class _Board extends CustomPainter {
  _Board(this.s) : _n = (s._letter, s._checked, s._strokes.length, s._strokes.isEmpty ? 0 : s._strokes.last.length);
  final _WriteBoardState s;
  final Object _n;

  @override
  void paint(Canvas canvas, Size size) {
    final l = s._letter;
    if (l == null) return;
    const all = Rect.fromLTWH(0, 0, _w, _w);
    canvas.save();
    canvas.scale(size.width / _w);

    /// [draw] in one colour, seen only where [cut] is ([mode] dstIn) or is not (dstOut).
    void part(void Function(Canvas) draw, void Function(Canvas) cut, BlendMode mode, Color color) {
      canvas.saveLayer(all, Paint()..colorFilter = ColorFilter.mode(color, BlendMode.srcIn));
      draw(canvas);
      canvas.saveLayer(all, Paint()..blendMode = mode);
      cut(canvas);
      canvas.restore();
      canvas.restore();
    }

    void letter(Canvas c) => l.paint(c);
    void fat(Canvas c) => l.paint(c, wide: true);
    canvas.saveLayer(all, Paint()..color = const Color(0x38000000));
    letter(canvas);
    canvas.restore();
    const black = Color(0xFF000000);
    if (!s._checked) {
      _ink(canvas, s._strokes, _blue, _pen);
    } else {
      part(letter, (c) => _ink(c, s._strokes, black, _near), BlendMode.dstOut, _yellow);
      part((c) => _ink(c, s._strokes, black, _pen), fat, BlendMode.dstIn, _green);
      part((c) => _ink(c, s._strokes, black, _pen), fat, BlendMode.dstOut, _red);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Board old) => old._n != _n;
}
