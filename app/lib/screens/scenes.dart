import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/album.dart';
import '../core/app.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/sticker.dart';

/// The ten scenes, each as the child left it.
class ScenesList extends StatelessWidget {
  const ScenesList({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), l = app.content.album.scenes;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 6, 12, isShort(context) ? 8 : 14),
      child: LayoutBuilder(
        builder: (_, c) => FillGrid(
          count: l.length,
          cols: c.maxHeight < c.maxWidth * 1.1 ? 4 : 2,
          gap: isShort(context) ? 7 : 10,
          tall: 1,
          item: (i) {
            final s = l[i], name = app.t(s.ar, s.en);
            return Press(
              label: name,
              onTap: () => Navigator.push(context, rise<void>(SceneScreen(scene: s))),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 3))],
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(color: goldLine, width: 2.5),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, .4),
                      child: SizedBox(
                        width: 320,
                        height: 400,
                        child: SceneView(scene: s, stickers: app.store.scene(s.id)),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xf51e1746)],
                          stops: [.4, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 3,
                      left: 6,
                      right: 6,
                      height: isShort(context) ? 26 : 36,
                      child: FitText(name, lines: 1, max: 20, min: 9, style: (z) => white(z, h: 1.2)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A scene with its stickers, in the room it gets (4 to 5).
class SceneView extends StatelessWidget {
  const SceneView({super.key, required this.scene, required this.stickers, this.wrap});
  final StickerScene scene;
  final List<Stuck> stickers;

  /// Makes a sticker answer to touches.
  final Widget Function(int, Widget)? wrap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) => Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: Image.asset(scene.picture(girl: App.of(context).store.girl), fit: BoxFit.cover, gaplessPlayback: true),
        ),
        for (final (i, e) in stickers.indexed)
          Positioned(
            left: (e.x - e.size / 2) / 100 * c.maxWidth,
            // each picture stands in a square, so its middle stays where the finger put it
            top: e.y / 100 * c.maxHeight - (_tall(e) / 2) / 100 * c.maxWidth,
            width: e.size / 100 * c.maxWidth,
            height: _tall(e) / 100 * c.maxWidth,
            child: wrap?.call(i, _pic(e)) ?? _pic(e),
          ),
      ],
    ),
  );

  /// The children are drawn standing (2 to 3); everything else is about as wide as it is tall.
  static double _tall(Stuck e) => e.size * (e.picture.startsWith('ch-') ? 1.5 : 1);
  static Widget _pic(Stuck e) => Transform.flip(
    flipX: e.turned,
    child: Image.asset(stickerImg(e.picture), fit: BoxFit.contain, gaplessPlayback: true),
  );
}

/// The finished scene as one picture, 1080 by 1350.
Future<Uint8List> scenePicture(StickerScene scene, List<Stuck> stickers, {required bool girl}) async {
  const w = 1080.0, h = 1350.0;
  Future<ui.Image> load(String asset) async {
    final d = await rootBundle.load(asset);
    return (await (await ui.instantiateImageCodec(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes))).getNextFrame()).image;
  }

  final rec = ui.PictureRecorder(), canvas = Canvas(rec), paint = Paint()..filterQuality = FilterQuality.medium;
  Rect whole(ui.Image i) => Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble());
  final back = await load(scene.picture(girl: girl)), fit = applyBoxFit(BoxFit.cover, whole(back).size, const Size(w, h));
  canvas.drawImageRect(back, Alignment.center.inscribe(fit.source, whole(back)), const Rect.fromLTWH(0, 0, w, h), paint);
  final pics = <String, ui.Image>{};
  for (final e in stickers) {
    final i = pics[e.picture] ??= await load(stickerImg(e.picture));
    final size = applyBoxFit(BoxFit.contain, whole(i).size, Size(e.size / 100 * w, SceneView._tall(e) / 100 * w)).destination;
    canvas.save();
    canvas.translate(e.x / 100 * w, e.y / 100 * h);
    if (e.turned) canvas.scale(-1, 1);
    canvas.drawImageRect(i, whole(i), Rect.fromCenter(center: Offset.zero, width: size.width, height: size.height), paint);
    canvas.restore();
  }
  final im = await rec.endRecording().toImage(w.toInt(), h.toInt()), png = await im.toByteData(format: ui.ImageByteFormat.png);
  for (final i in [back, im, ...pics.values]) {
    i.dispose();
  }
  return png!.buffer.asUint8List();
}

/// Stick, move, make bigger or smaller, turn, take away, and keep the picture.
class SceneScreen extends StatefulWidget {
  const SceneScreen({super.key, required this.scene});
  final StickerScene scene;
  @override
  State<SceneScreen> createState() => _SceneState();
}

class _SceneState extends State<SceneScreen> {
  late final App _app = App.read(context);
  late List<Stuck> _l = _app.store.scene(widget.scene.id);
  final _board = GlobalKey();
  final _undo = <List<Stuck>>[];
  final _random = Random();
  int _sel = -1;
  bool _busy = false;

  /// Where the finger holds a sticker that is moved, from its middle.
  Offset _grip = Offset.zero;

  /// Above the finger, so the child sees what is carried.
  static const _lift = 24.0;

  void _keep() => _undo.add([..._l]);
  void _save() => _app.store.setScene(widget.scene.id, _l);

  Offset? _part(Offset global) {
    final box = _board.currentContext!.findRenderObject()! as RenderBox, p = box.globalToLocal(global);
    return (Offset.zero & box.size).contains(p) ? Offset(p.dx / box.size.width * 100, p.dy / box.size.height * 100) : null;
  }

  void _put(String k, Offset p) {
    if (_l.length >= StickerScene.most) {
      _app.sound.fx(Fx.no);
      cheer(context, 'r/ui-eraser', _app.t('امتلأ المشهد. أزل ملصقا لتضع غيره.', 'The scene is full. Remove a sticker to add another.'));
      return;
    }
    _keep();
    setState(() {
      _l = [..._l, Stuck(k, 0, 0, _app.content.album.sizeOf(k)).at(p.dx, p.dy)];
      _sel = _l.length - 1;
    });
    _app.sound.fx(Fx.ok);
    _save();
  }

  void _change(Stuck Function(Stuck) f) {
    _keep();
    setState(() => _l = [..._l]..[_sel] = f(_l[_sel]));
    _save();
  }

  void _remove() {
    _keep();
    setState(() {
      _l = [..._l]..removeAt(_sel);
      _sel = -1;
    });
    _save();
  }

  /// Takes back the last thing; in a scene of another day, the last sticker.
  void _back() {
    setState(() {
      _l = _undo.isEmpty ? _l.sublist(0, _l.length - 1) : _undo.removeLast();
      _sel = -1;
    });
    _save();
  }

  Future<void> _photo() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final png = await scenePicture(widget.scene, _l, girl: _app.store.girl);
      if (mounted) await saveToPhotos(context, png, 'rabee-${widget.scene.id}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), s = widget.scene;
    return Scaffold(
      body: Sky(
        place: 'br-room-nt',
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(
                  title: t(s.ar, s.en),
                  end: RoundPic(
                    picture: 'r/ui-repeat',
                    flip: true,
                    size: short ? 48 : 56,
                    label: t('تراجع', 'Undo'),
                    onTap: _undo.isEmpty && _l.isEmpty ? null : _back,
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, c) {
                      // two rows of stickers where the scene gives up little for them
                      final tools = short ? 50.0 : 60.0, save = short ? 58.0 : 66.0;
                      final left = c.maxHeight - tools - save - 34 - (c.maxWidth - 24) / StickerScene.ratio, rows = !short && left >= 70 ? 2 : 1;
                      final cell = rows == 2 ? (left / 2).clamp(62.0, 96.0) : (short ? 60.0 : 80.0);
                      return Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                              child: Center(
                                child: AspectRatio(aspectRatio: StickerScene.ratio, child: _scene(app)),
                              ),
                            ),
                          ),
                          SizedBox(height: tools, child: _tools(app)),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: cell * rows,
                            child: _Tray(
                              pictures: s.pictures,
                              rows: rows,
                              onTap: (k) => _put(k, Offset(30 + _random.nextDouble() * 40, 45 + _random.nextDouble() * 30)),
                              board: _board,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(12, 6, 12, short ? 6 : 12),
                            child: BigButton(
                              text: t('احفظ في الصور', 'Save to photos'),
                              picture: 'r/sk-heart',
                              height: save - 6,
                              onTap: _l.isEmpty || _busy ? null : _photo,
                            ),
                          ),
                        ],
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

  Widget _scene(App app) => DragTarget<String>(
    onAcceptWithDetails: (d) {
      final w = _size(d.data), p = _part(d.offset + Offset(w.width / 2, w.height / 2));
      if (p != null) _put(d.data, p);
    },
    builder: (_, over, _) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: over.isEmpty ? goldLine : good, width: 4),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .16), blurRadius: 16, offset: const Offset(0, 7))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: GestureDetector(
          onTap: () => setState(() => _sel = -1),
          child: Stack(
            key: _board,
            fit: StackFit.expand,
            children: [
              SceneView(
                scene: widget.scene,
                stickers: _l,
                wrap: (i, pic) => Semantics(
                  label: app.t('ملصق ${app.store.num(i + 1)}', 'Sticker ${i + 1}'),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      app.sound.fx(Fx.tap);
                      setState(() => _sel = i);
                    },
                    onPanDown: (d) => _grip = d.globalPosition,
                    onPanStart: (d) {
                      final p = _part(_grip) ?? Offset(_l[i].x, _l[i].y);
                      _keep();
                      setState(() => _sel = i);
                      _grip = Offset(_l[i].x, _l[i].y) - p;
                    },
                    onPanUpdate: (d) {
                      final box = _board.currentContext!.findRenderObject()! as RenderBox, p = box.globalToLocal(d.globalPosition);
                      setState(() => _l = [..._l]..[i] = _l[i].at(p.dx / box.size.width * 100 + _grip.dx, p.dy / box.size.height * 100 + _grip.dy));
                    },
                    onPanEnd: (_) => _save(),
                    child: i == _sel ? CustomPaint(foregroundPainter: const _Frame(), child: pic) : pic,
                  ),
                ),
              ),
              if (_l.isEmpty)
                IgnorePointer(
                  child: Center(
                    child: FractionallySizedBox(
                      widthFactor: .78,
                      child: Panel(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Floaty(child: Image.asset(img('r/ui-hand'), width: 46)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                app.t('اسحب ملصقا وضعه في المشهد', 'Drag a sticker into the scene'),
                                textAlign: TextAlign.center,
                                style: disp(20, w: FontWeight.w600, h: 1.3),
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
        ),
      ),
    ),
  );

  /// The size a sticker of the tray will have in the scene.
  Size _size(String k) => _Tray.sizeOn(_board, _app, k);

  Widget _tools(App app) {
    final t = app.t, on = _sel >= 0 && _sel < _l.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (icon, name, act) in <(IconData, String, VoidCallback)>[
            (Icons.add_rounded, t('أكبر', 'Bigger'), () => _change((x) => x.bigger)),
            (Icons.remove_rounded, t('أصغر', 'Smaller'), () => _change((x) => x.smaller)),
            (Icons.swap_horiz_rounded, t('أدره', 'Turn'), () => _change((x) => x.flipped)),
            (Icons.delete_rounded, t('أزله', 'Remove'), _remove),
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Press(
                  label: name,
                  onTap: on ? act : null,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: on ? 1 : .55,
                    child: Container(
                      decoration: BoxDecoration(
                        color: paper,
                        border: Border.all(color: on ? goldLine : Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 3))],
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            flex: 3,
                            child: FittedBox(child: Icon(icon, color: icon == Icons.delete_rounded ? wood : teal)),
                          ),
                          Expanded(
                            flex: 2,
                            child: FitText(name, lines: 1, max: 17, min: 9, style: (z) => disp(z, w: FontWeight.w600, h: 1.1)),
                          ),
                          const SizedBox(height: 3),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The stickers that suit the scene. Dragging one upward takes it out; sideways turns to the next ones; a touch is enough too.
class _Tray extends StatelessWidget {
  const _Tray({required this.pictures, required this.rows, required this.onTap, required this.board});
  final List<String> pictures;
  final int rows;
  final ValueChanged<String> onTap;
  final GlobalKey board;

  static Size sizeOn(GlobalKey board, App app, String k) {
    final w = (board.currentContext!.size!.width) * app.content.album.sizeOf(k) / 100;
    return Size(w, k.startsWith('ch-') ? w * 1.5 : w);
  }

  @override
  Widget build(BuildContext context) => _Strip(
    count: pictures.length,
    rows: rows,
    item: (i) {
      final app = App.of(context), k = pictures[i];
      final cell = Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: goldLine, width: 2),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 2))],
        ),
        child: SizedBox.expand(child: Image.asset(stickerImg(k))),
      );
      // known when the drag starts
      var z = Size.zero;
      return Draggable<String>(
        key: ValueKey(k),
        data: k,
        affinity: Axis.vertical,
        maxSimultaneousDrags: 1,
        dragAnchorStrategy: (_, _, _) {
          z = sizeOn(board, app, k);
          return Offset(z.width / 2, z.height / 2 + _SceneState._lift);
        },
        feedback: Builder(
          builder: (_) => Image.asset(stickerImg(k), width: z.width, height: z.height),
        ),
        childWhenDragging: Opacity(opacity: .4, child: cell),
        child: Press(label: app.t('ملصق جديد ${app.store.num(i + 1)}', 'New sticker ${i + 1}'), onTap: () => onTap(k), child: cell),
      );
    },
  );
}

/// Pages of small pictures between two arrows.
class _Strip extends StatefulWidget {
  const _Strip({required this.count, required this.rows, required this.item});
  final int count, rows;
  final Widget Function(int) item;
  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _c = PageController();
  int _at = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go(int p) => _c.animateToPage(p, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      const arrow = 46.0;
      final cell = c.maxHeight / widget.rows, all = ((c.maxWidth - 16) / cell).floor() * widget.rows >= widget.count;
      final w = c.maxWidth - 16 - (all ? 0 : 2 * arrow), cols = max(1, (w / cell).floor()), per = cols * widget.rows, pages = (widget.count / per).ceil();
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            if (!all) Arrow(next: false, size: arrow, onTap: _at > 0 ? () => _go(_at - 1) : null),
            Expanded(
              child: PageView.builder(
                controller: _c,
                itemCount: pages,
                onPageChanged: (p) => setState(() => _at = p),
                itemBuilder: (_, p) => Column(
                  children: [
                    for (var r = 0; r < widget.rows; r++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var k = 0; k < cols; k++)
                              Expanded(child: p * per + r * cols + k < widget.count ? widget.item(p * per + r * cols + k) : const SizedBox()),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!all) Arrow(next: true, size: arrow, onTap: _at < pages - 1 ? () => _go(_at + 1) : null),
          ],
        ),
      );
    },
  );
}

/// Shows which sticker the tools change.
class _Frame extends CustomPainter {
  const _Frame();
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).inflate(4), const Radius.circular(14));
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    canvas.drawRRect(r, line(const Color(0x990B6A5A), 6));
    canvas.drawRRect(r, line(Colors.white, 3));
    for (final p in [r.outerRect.topCenter, r.outerRect.bottomCenter, r.outerRect.centerLeft, r.outerRect.centerRight]) {
      canvas.drawCircle(p, 4, Paint()..color = sun);
      canvas.drawCircle(p, 4, line(teal, 1.5));
    }
  }

  @override
  bool shouldRepaint(_Frame old) => false;
}
