import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/art.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import 'printables.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/sticker.dart';
import '../widgets/timed.dart';

/// Page to draw on -> its name. The empty page comes first.
const drawPages = {
  'free': ('ورقة بيضاء', 'White page'),
  'cp-butterfly': ('فراشة', 'Butterfly'),
  'cp-car': ('سيارة', 'Car'),
  'cp-mosque': ('مسجد', 'Mosque'),
  'cp-flower': ('أزهار', 'Flowers'),
  'cp-fish': ('سمكة', 'Fish'),
  'cp-boat': ('قارب', 'Boat'),
  'cp-house': ('بيت', 'House'),
  'cp-lantern': ('فانوس', 'Lantern'),
  'rd-0': ('فانوس رمضان', 'Ramadan lantern'),
  'rd-1': ('هلال ونجوم', 'Crescent and stars'),
  'rd-2': ('مائدة الإفطار', 'Iftar table'),
  'rd-3': ('المسجد', 'The mosque'),
  'rd-4': ('سجادة الصلاة', 'Prayer mat'),
  'rd-5': ('المصحف', 'The Quran'),
  'rd-6': ('طبق الكعك', 'Plate of cookies'),
  'rd-7': ('هدية العيد', 'Eid gift'),
  'rd-8': ('الكعبة', 'The Kaaba'),
  'rd-9': ('الصدقة', 'Charity'),
};

/// Tests change where the pictures are kept.
ArtFiles artFiles = ArtFiles();

/// All pictures to colour. The ones the child has coloured show their colours.
class DrawingsScreen extends StatefulWidget {
  const DrawingsScreen({super.key});
  @override
  State<DrawingsScreen> createState() => _DrawingsScreenState();
}

class _DrawingsScreenState extends State<DrawingsScreen> {
  Map<String, Uint8List> _mine = {};

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) App.read(context).teacher.say(['ارسم ولون ما تحب']);
    });
  }

  Future<void> _load() async {
    final m = await artFiles.all(App.read(context).store.currentId, drawPages.keys.toList());
    if (mounted && m.isNotEmpty) setState(() => _mine = m);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, keys = drawPages.keys.toList(), short = isShort(context);
    return Timed(
      'draw',
      child: Scaffold(
        body: Sky(
          place: 'sc-farm',
          child: SafeArea(
            child: Column560(
              max: 900,
              child: Column(
                children: [
                  TopBar(
                    title: t('الرسم والتلوين', 'Drawing and colouring'),
                    end: RoundPic(
                      picture: 'n/ic-print',
                      size: short ? 48 : 56,
                      label: t('المطبوعات', 'Printables'),
                      onTap: () => Navigator.push(context, rise<void>(const PrintablesScreen())),
                    ),
                  ),
                  Expanded(
                    child: Pages(
                      count: keys.length,
                      tile: short ? const Size(130, 122) : const Size(160, 166),
                      maxCols: 4,
                      item: (_, i) {
                        final k = keys[i], name = drawPages[k]!;
                        return Press(
                          label: t(name.$1, name.$2),
                          onTap: () async {
                            await Navigator.push(context, rise<void>(ColorScreen(page: k, before: k == 'free' ? null : _mine[k])));
                            _load();
                          },
                          child: Panel(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                            child: Column(
                              children: [
                                Expanded(
                                  child: _mine[k] != null
                                      ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.memory(_mine[k]!, gaplessPlayback: true))
                                      : Image.asset(img(k == 'free' ? 'n/ic-draw' : 'r/$k')),
                                ),
                                SizedBox(
                                  height: 30,
                                  child: FitText(t(name.$1, name.$2), lines: 1, max: 19, min: 10, style: (z) => disp(z, w: FontWeight.w600, h: 1.3)),
                                ),
                              ],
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
      ),
    );
  }
}

const _colors = [
  Color(0xFFFF5A5F),
  Color(0xFFFF9F43),
  Color(0xFFFFD43B),
  Color(0xFF7BD85E),
  Color(0xFF1FA971),
  Color(0xFF54C7F5),
  Color(0xFF3B6FE0),
  Color(0xFFA06BE8),
  Color(0xFFFF8FC4),
  Color(0xFF9B6A43),
  Color(0xFFFFD9B8),
  Color(0xFF3A4654),
];

class _Stroke {
  _Stroke(this.color, this.width, Offset p) : path = Path()..addOval(Rect.fromCircle(center: p, radius: .01)), points = [p] {
    path.moveTo(p.dx, p.dy);
  }

  /// None for the eraser.
  final Color? color;
  final double width;
  final Path path;
  final List<Offset> points;
  void to(Offset p) {
    final a = points.last;
    path.quadraticBezierTo(a.dx, a.dy, (a.dx + p.dx) / 2, (a.dy + p.dy) / 2);
    points.add(p);
  }
}

/// A small picture put on the page. Stickers lie above the lines.
typedef _Stamp = ({int kind, Offset at, double size});

const _stamps = [
  ('r/sk-star', 'نجمة', 'Star'),
  ('r/sk-moon', 'هلال', 'Crescent'),
  ('r/sk-heart', 'قلب', 'Heart'),
  ('r/sk-flower', 'زهرة', 'Flower'),
  ('r/sk-sun', 'شمس', 'Sun'),
  ('r/sk-butterfly', 'فراشة', 'Butterfly'),
];

enum _Tool { fill, brush, eraser, stamp }

/// One picture: touch a part and it fills with the colour, or draw with a finger. Nothing is wrong here.
class ColorScreen extends StatefulWidget {
  const ColorScreen({super.key, required this.page, this.before});
  final String page;

  /// The picture as the child left it.
  final Uint8List? before;
  @override
  State<ColorScreen> createState() => _ColorScreenState();
}

class _ColorScreenState extends State<ColorScreen> {
  late final App _app = App.read(context);
  late _Tool _with = widget.page == 'free' ? _Tool.brush : _Tool.fill;
  bool get _brush => _with != _Tool.fill;
  int _size = 1;
  static const _widths = [16.0, 34.0, 66.0];
  int _color = 0;
  Coloring? _c;
  ui.Image? _lines, _fills, _old;
  final _strokes = <_Stroke>[];
  final _stuck = <_Stamp>[];
  int _stamp = 0;
  Map<int, ui.Image> _pics = {};

  /// How to take back each thing that was done.
  final _undo = <VoidCallback>[];
  bool _busy = false, _win = false;

  bool get _free => widget.page == 'free';

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _app.teacher.say([_free ? 'ارسم ولون ما تحب' : 'اختر لونا ولون الصورة كما تحب']);
    });
  }

  Future<ui.Image> _decode(Uint8List b) async => (await (await ui.instantiateImageCodec(b)).getNextFrame()).image;

  Future<void> _loadStamps() async {
    final m = <int, ui.Image>{};
    for (var i = 0; i < _stamps.length; i++) {
      m[i] = await _decode((await rootBundle.load(img(_stamps[i].$1))).buffer.asUint8List());
    }
    if (mounted) setState(() => _pics = m);
  }

  Future<void> _load() async {
    _loadStamps();
    if (_free) return;
    final data = await rootBundle.load(img('r/${widget.page}'));
    final im = await _decode(data.buffer.asUint8List()), px = await im.toByteData();
    final old = widget.before == null ? null : await _decode(widget.before!);
    if (!mounted || px == null) return;
    setState(() {
      _lines = im;
      _old = old;
      _c = Coloring(im.width, im.height, px.buffer.asUint8List());
    });
  }

  @override
  void dispose() {
    _app.sound.stop();
    _lines?.dispose();
    _fills?.dispose();
    _old?.dispose();
    for (final i in _pics.values) {
      i.dispose();
    }
    super.dispose();
  }

  Future<void> _paint() async {
    final c = _c!, done = Completer<ui.Image>();
    ui.decodeImageFromPixels(c.rgba, c.w, c.h, ui.PixelFormat.rgba8888, done.complete);
    final im = await done.future;
    if (!mounted) return im.dispose();
    setState(() {
      _fills?.dispose();
      _fills = im;
    });
  }

  /// [p] is a place in the picture, 0..1000 each way.
  void _tap(Offset p) {
    final c = _c;
    if (c == null || _brush) return;
    final x = (p.dx * c.w / 1000).round(), y = (p.dy * c.h / 1000).round();
    final was = c.fill(x, y, _colors[_color].toARGB32());
    if (was == null) return;
    _undo.add(() {
      c.fill(x, y, was);
      _paint();
    });
    _app.sound.fx(Fx.drop);
    HapticFeedback.lightImpact();
    _paint();
  }

  void _back() {
    if (_undo.isEmpty) return;
    setState(() => _undo.removeLast()());
  }

  /// A white page again. It can be taken back, so nothing is asked.
  void _clear() {
    final strokes = [..._strokes], stuck = [..._stuck], old = _old, was = _c == null ? null : Uint8List.fromList(_c!.rgba);
    _app.sound.fx(Fx.drop);
    setState(() {
      _strokes.clear();
      _stuck.clear();
      _old = null;
      _undo.add(() {
        _strokes
          ..clear()
          ..addAll(strokes);
        _stuck
          ..clear()
          ..addAll(stuck);
        _old = old;
        if (was != null) {
          _c!.rgba.setAll(0, was);
          _paint();
        }
      });
    });
    if (_c != null) {
      _c!.clear();
      _paint();
    }
  }

  bool get _blank => _strokes.isEmpty && _stuck.isEmpty && _old == null && _undo.isEmpty;

  Future<Uint8List> _picture(int side) async {
    final rec = ui.PictureRecorder(), canvas = Canvas(rec);
    canvas.scale(side / 1000);
    _Sheet(this).paint(canvas, const Size(1000, 1000));
    final im = await rec.endRecording().toImage(side, side), png = await im.toByteData(format: ui.ImageByteFormat.png);
    im.dispose();
    return png!.buffer.asUint8List();
  }

  bool _saving = false;
  Future<void> _photo() async {
    if (_saving) return;
    _saving = true;
    try {
      final png = await _picture(1200);
      if (mounted) await saveToPhotos(context, png, 'rabee-${widget.page}');
    } finally {
      _saving = false;
    }
  }

  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await artFiles.save(_app.store.currentId, widget.page, await _picture(600));
    } catch (_) {
      // no room on the device: the picture was still fun
    }
    if (mounted) setState(() => _win = true);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), name = drawPages[widget.page]!;
    if (_win) {
      return Scaffold(
        body: Sky(
          place: 'sc-farm',
          child: SafeArea(
            child: Column560(
              child: Column(
                children: [
                  Expanded(
                    child: WinView(
                      title: t('ما أجمل رسمتك!', 'What a lovely picture!'),
                      picture: 'n/ic-draw',
                      lines: const ['ما شاء الله', 'رائع'],
                      button: t('رسمة أخرى', 'Another picture'),
                      buttonPicture: 'n/ic-draw',
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: BigButton(
                      text: t('احفظ في الصور', 'Save to photos'),
                      picture: 'r/sk-heart',
                      color: app.world.acc,
                      textColor: ink,
                      height: short ? 60 : 72,
                      onTap: _photo,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: Sky(
        place: 'sc-farm',
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(
                  title: t(name.$1, name.$2),
                  end: RoundPic(
                    picture: 'r/ui-check',
                    size: short ? 48 : 56,
                    label: t('انتهيت', 'Finished'),
                    onTap: _undo.isEmpty && _old == null ? null : _finish,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: LayoutBuilder(
                          builder: (_, c) {
                            final k = 1000 / c.maxWidth;
                            return GestureDetector(
                              onTapUp: (d) => switch (_with) {
                                _Tool.fill => _tap(d.localPosition * k),
                                _Tool.stamp => _stick(d.localPosition * k),
                                _ => _dot(d.localPosition * k),
                              },
                              onPanStart: _brush && _with != _Tool.stamp ? (d) => _dot(d.localPosition * k) : null,
                              onPanUpdate: _brush && _with != _Tool.stamp ? (d) => setState(() => _strokes.last.to(d.localPosition * k)) : null,
                              child: Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [BoxShadow(color: ink.withValues(alpha: .16), blurRadius: 18, offset: const Offset(0, 7))],
                                ),
                                child: Semantics(
                                  label: t(name.$1, name.$2),
                                  child: CustomPaint(key: const ValueKey('sheet'), painter: _Sheet(this), size: Size.infinite),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                _palette(app, short),
                Padding(
                  padding: EdgeInsets.fromLTRB(12, 8, 12, short ? 8 : 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (!_free) _tool(app, _Tool.fill, 'g/drop', t('تعبئة', 'Fill')),
                      _tool(app, _Tool.brush, 'r/rt-draw', t('فرشاة', 'Brush')),
                      _tool(app, _Tool.stamp, _stamps[_stamp].$1, t('ملصقات', 'Stickers')),
                      _tool(app, _Tool.eraser, 'r/ui-eraser', t('ممحاة', 'Eraser')),
                      _thick(app),
                      RoundPic(picture: 'r/ui-repeat', flip: true, size: _toolSize(context), label: t('تراجع', 'Undo'), onTap: _undo.isEmpty ? null : _back),
                      RoundPic(picture: 'r/ui-sheet', size: _toolSize(context), label: t('ورقة جديدة', 'New page'), onTap: _blank ? null : _clear),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A sticker is taken off with the eraser, as the web app does.
  void _stick(Offset p) {
    if (_pics.isEmpty) return;
    _app.sound.fx(Fx.pop);
    setState(() {
      _stuck.add((kind: _stamp, at: p, size: [120.0, 180.0, 260.0][_size]));
      _undo.add(_stuck.removeLast);
    });
  }

  void _dot(Offset p) => setState(() {
    if (_with == _Tool.eraser) {
      final i = _stuck.lastIndexWhere((x) => (x.at - p).distance < x.size * .45);
      if (i >= 0) {
        final x = _stuck.removeAt(i);
        _undo.add(() => _stuck.insert(i, x));
        return;
      }
    }
    final wide = _widths[_size], rubber = _with == _Tool.eraser;
    _strokes.add(_Stroke(rubber ? null : _colors[_color], rubber ? wide * 1.6 : wide, p));
    _undo.add(_strokes.removeLast);
  });

  Widget _palette(App app, bool short) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      children: [
        if (_with == _Tool.stamp)
          _stampRow(app, short)
        else
          for (final from in [0, 6])
            Row(
              children: [
                for (var i = from; i < from + 6; i++)
                  Expanded(
                    child: Press(
                      label: app.t('لون ${app.store.num(i + 1)}', 'Colour ${i + 1}'),
                      onTap: () => setState(() => _color = i),
                      child: SizedBox(
                        height: short ? 46 : 60,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: i == _color ? (short ? 46 : 58) : (short ? 36 : 44),
                            height: i == _color ? (short ? 46 : 58) : (short ? 36 : 44),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _colors[i],
                              border: Border.all(color: Colors.white, width: i == _color ? 6 : 4),
                              boxShadow: [
                                BoxShadow(
                                  color: ink.withValues(alpha: i == _color ? .35 : .15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      ],
    ),
  );

  /// The stickers take the place of the colours, so nothing moves.
  Widget _stampRow(App app, bool short) => SizedBox(
    height: short ? 92 : 120,
    child: Row(
      children: [
        for (var i = 0; i < _stamps.length; i++)
          Expanded(
            child: Press(
              label: app.t(_stamps[i].$2, _stamps[i].$3),
              onTap: () => setState(() => _stamp = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.all(3),
                padding: EdgeInsets.all(i == _stamp ? 2 : 7),
                decoration: BoxDecoration(
                  color: i == _stamp ? Colors.white : Colors.white.withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: i == _stamp ? app.world.acc : Colors.transparent, width: 4),
                ),
                child: AspectRatio(aspectRatio: 1, child: Image.asset(img(_stamps[i].$1))),
              ),
            ),
          ),
      ],
    ),
  );

  /// All tools stand in one row, also on a narrow phone.
  double _toolSize(BuildContext c) {
    final n = _free ? 6 : 7, w = MediaQuery.sizeOf(c).width.clamp(0.0, 760.0);
    return ((w - 24) / n - 4).clamp(38.0, isShort(c) ? 50.0 : 62.0);
  }

  Widget _tool(App app, _Tool tool, String pic, String name) {
    final on = _with == tool, z = _toolSize(context);
    return Press(
      label: name,
      onTap: () => setState(() => _with = tool),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: z,
        height: z,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: on ? app.world.acc : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: on ? [BoxShadow(color: ink.withValues(alpha: .25), blurRadius: 8, offset: const Offset(0, 3))] : null,
        ),
        child: Image.asset(img(pic)),
      ),
    );
  }

  /// Thin, middle, thick: each touch takes the next one.
  Widget _thick(App app) {
    final z = _toolSize(context), d = [8.0, 18.0, 32.0][_size];
    return Press(
      label: app.t('سمك الخط ${app.store.num(_size + 1)}', 'Thickness ${_size + 1}'),
      onTap: _brush ? () => setState(() => _size = (_size + 1) % 3) : null,
      child: Opacity(
        opacity: _brush ? 1 : .4,
        child: Container(
          width: z,
          height: z,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: d,
            height: d,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _with == _Tool.eraser ? const Color(0xFFB9C7D3) : _colors[_color]),
          ),
        ),
      ),
    );
  }
}

class _Sheet extends CustomPainter {
  _Sheet(this.s)
    : _n = (s._fills, s._lines, s._old, s._stuck.length, s._pics.length, s._strokes.length, s._strokes.isEmpty ? 0 : s._strokes.last.points.length);
  final _ColorScreenState s;
  final Object _n;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1000);
    const all = Rect.fromLTWH(0, 0, 1000, 1000);
    canvas.drawRect(all, Paint()..color = Colors.white);
    void image(ui.Image? i) {
      if (i != null) canvas.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), all, Paint()..filterQuality = FilterQuality.medium);
    }

    // what the eraser takes away shows the white page
    canvas.saveLayer(all, Paint());
    image(s._old);
    image(s._fills);
    for (final x in s._strokes) {
      canvas.drawPath(
        x.path,
        Paint()
          ..color = x.color ?? const Color(0xFF000000)
          ..blendMode = x.color == null ? BlendMode.clear : BlendMode.srcOver
          ..style = PaintingStyle.stroke
          ..strokeWidth = x.width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();
    image(s._lines);
    for (final x in s._stuck) {
      final i = s._pics[x.kind]!;
      canvas.drawImageRect(
        i,
        Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
        Rect.fromCenter(center: x.at, width: x.size, height: x.size * i.height / i.width),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Sheet old) => old._n != _n;
}
