import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/app.dart';
import '../core/sheets.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'day.dart';
import 'own.dart';
import 'write.dart';

/// Opens the phone's own print window with one A4 page that is this picture. Tests put their own in its place.
Future<bool> Function(Uint8List png, String name) printPage = _systemPrint;

Future<bool> _systemPrint(Uint8List png, String name) => Printing.layoutPdf(
  name: name,
  format: PdfPageFormat.a4,
  onLayout: (f) {
    final doc = pw.Document(title: name)
      ..addPage(
        pw.Page(
          pageFormat: f,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Center(child: pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain)),
        ),
      );
    return doc.save();
  },
);

/// The kinds of pages: id, Arabic, English.
const _kinds = [
  ('pc', 'تلوين', 'Colouring'),
  ('pl', 'خطوط القص', 'Scissors lines'),
  ('pf', 'قص الأشكال', 'Cut out'),
  ('pg', 'قص ولصق', 'Cut and paste'),
  ('fa', 'وجوه الحيوانات', 'Animal faces'),
  ('mt', 'قص وطابق', 'Cut and match'),
  ('tl', 'تتبع الخط', 'Trace the line'),
  ('pt', 'أكمل الصورة', 'Finish the picture'),
  ('ar', 'حروف عربية', 'Arabic letters'),
  ('en', 'حروف إنجليزية', 'English letters'),
  ('num', 'أرقام', 'Numbers'),
  ('tab', 'جداول', 'Tables'),
];
const _tables = [('الجدول الأسبوعي', 'My week', 'n/ic-habits'), ('روتيني اليومي', 'My day', 'r/tm-am'), ('جدول صيام رمضان', 'Ramadan fasting', 'r/ic-ramadan')];

int _count(String k) => k == 'tab' ? _tables.length : sheetPages[k]?.length ?? sheetLetters[k]!.length;

/// Pages to print. Children look and choose; printing is a grown-up's step.
class PrintablesScreen extends StatefulWidget {
  const PrintablesScreen({super.key, this.kind, this.page, this.parents = false});
  final String? kind;
  final int? page;

  /// Opened from the parents' page: the code was already given.
  final bool parents;
  @override
  State<PrintablesScreen> createState() => _PrintablesState();
}

class _PrintablesState extends State<PrintablesScreen> {
  late String? _kind = widget.kind;
  late int? _page = widget.page;
  final _sheet = GlobalKey();
  bool _busy = false;

  String _name(App app, String k, int i) {
    if (k == 'tab') return app.t(_tables[i].$1, _tables[i].$2);
    final p = sheetPages[k];
    return p == null ? sheetLetters[k]![i] : app.t(p[i].$1, p[i].$2);
  }

  void _back() => setState(() => _page != null ? _page = null : _kind = null);

  Future<void> _print(App app) async {
    if (_busy) return;
    if (!widget.parents && !await askParents(context)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final im = await (_sheet.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
      final png = (await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      im.dispose();
      await printPage(png, '${app.t('ربيع', 'Rabee')} - ${_name(app, _kind!, _page!)}');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(app.t('لم تفتح الطباعة، جرب مرة أخرى', 'Printing did not open, try again'), style: txt(17, color: Colors.white)),
          ),
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, k = _kind, p = _page;
    final deep = p != null ? widget.page == null : (k != null && widget.kind == null);
    return PopScope(
      canPop: !deep && (widget.parents || widget.kind != null || !app.store.asksPin),
      onPopInvokedWithResult: (done, _) async {
        if (done) return;
        if (deep) return _back();
        if (await askParents(context) && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        body: Sky(
          place: 'br-room-am',
          child: SafeArea(
            child: Column560(
              max: 900,
              child: Column(
                children: [
                  TopBar(
                    title: k == null
                        ? t('المطبوعات', 'Printables')
                        : p == null
                        ? _kindName(app, k)
                        : _name(app, k, p),
                    // on a letter the child writes, so printing is the smaller button
                    end: p != null && sheetLetters.containsKey(k)
                        ? RoundPic(picture: 'n/ic-print', size: isShort(context) ? 48 : 56, label: t('اطبع', 'Print'), onTap: () => _print(app))
                        : null,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: KeyedSubtree(
                        key: ValueKey('$k ${p != null}'),
                        child: k == null
                            ? _all(app)
                            : p == null
                            ? _pages(app, k)
                            : _preview(app, k, p),
                      ),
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

  String _kindName(App app, String k) {
    final x = _kinds.firstWhere((x) => x.$1 == k);
    return app.t(x.$2, x.$3);
  }

  Widget _thumb(App app, String k, int i) {
    if (k == 'tab') return Image.asset(img(_tables[i].$3), fit: BoxFit.contain);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: Colors.white,
        child: Image.asset(
          'assets/sheets/$k$i.webp',
          cacheWidth: 360,
          fit: BoxFit.cover,
          alignment: Alignment(0, k == 'pl' ? -.55 : .1),
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }

  Widget _tile(String name, Widget picture, VoidCallback onTap, {Color ribbon = const Color(0xFFFFECB7)}) => Press(
    label: name,
    onTap: onTap,
    child: Panel(
      radius: 21,
      padding: const EdgeInsets.all(3),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: SizedBox(width: double.infinity, child: picture),
            ),
          ),
          Container(
            height: isShort(context) ? 29 : 36,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: ribbon,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(17)),
            ),
            child: FitText(name, lines: 2, max: 19, min: 9, style: (z) => disp(z, h: 1.12)),
          ),
        ],
      ),
    ),
  );

  Widget _all(App app) => Pages(
    count: _kinds.length,
    tile: isShort(context) ? const Size(92, 98) : const Size(108, 128),
    maxCols: 4,
    item: (_, i) {
      final (k, ar, en) = _kinds[i];
      final letters = sheetLetters[k];
      return _tile(
        app.t(ar, en),
        letters == null
            ? _thumb(app, k, k == 'pl' ? 3 : 0)
            : FittedBox(
                child: Text(
                  letters.substring(0, 3).split('').join(' '),
                  textDirection: k == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  style: disp(60, color: const Color(0xFF00695E), h: 1.35),
                ),
              ),
        () => setState(() => _kind = k),
        ribbon: const [Color(0xFFFFE5AD), Color(0xFFC8F3E9), Color(0xFFE4D9FF), Color(0xFFFFDAD5)][i % 4],
      );
    },
  );

  Widget _pages(App app, String k) {
    final letters = sheetLetters[k], short = isShort(context);
    return Pages(
      count: _count(k),
      tile: letters != null
          ? (short ? const Size(56, 60) : const Size(74, 84))
          : k == 'tab'
          ? const Size(130, 130)
          : (short ? const Size(120, 128) : const Size(150, 176)),
      maxCols: letters != null ? 6 : 4,
      item: (_, i) => letters != null
          ? Press(
              label: letters[i],
              onTap: () => setState(() => _page = i),
              child: Panel(
                radius: 18,
                color: i.isEven ? const Color(0xFFFFF6D9) : const Color(0xFFE8FBF9),
                padding: const EdgeInsets.all(4),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: FittedBox(child: Text(letters[i], style: disp(40, h: 1.25))),
                      ),
                    ),
                    if (!short && k != 'num' && app.content.letters[k]![i].$1.isNotEmpty) Image.asset(img(app.content.letters[k]![i].$1), height: 35),
                  ],
                ),
              ),
            )
          : _tile(_name(app, k, i), _thumb(app, k, i), () => setState(() => _page = i)),
    );
  }

  Widget _preview(App app, String k, int p) {
    final short = isShort(context), n = _count(k);
    if (sheetLetters.containsKey(k)) {
      return WriteBoard(
        key: ValueKey('$k$p'),
        kind: k,
        page: p,
        onPage: (i) => setState(() => _page = i),
        under: RepaintBoundary(
          key: _sheet,
          child: SheetPage(kind: k, page: p),
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: FittedBox(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1CB),
                  borderRadius: BorderRadius.circular(38),
                  border: Border.all(color: goldLine, width: 8),
                  boxShadow: [BoxShadow(color: ink.withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: RepaintBoundary(
                  key: _sheet,
                  child: SheetPage(kind: k, page: p),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(14, 0, 14, short ? 8 : 14),
          child: Row(
            children: [
              Arrow(next: false, size: short ? 54 : 66, onTap: p == 0 ? null : () => setState(() => _page = p - 1)),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(text: app.t('اطبع', 'Print'), picture: 'n/ic-print', height: short ? 58 : 74, onTap: () => _print(app)),
              ),
              const SizedBox(width: 10),
              Arrow(next: true, size: short ? 54 : 66, onTap: p == n - 1 ? null : () => setState(() => _page = p + 1)),
            ],
          ),
        ),
      ],
    );
  }
}

/// One A4 page, as it is printed: the child's name above, and the drawing or the table.
class SheetPage extends StatelessWidget {
  const SheetPage({super.key, required this.kind, required this.page});
  final String kind;
  final int page;
  static const size = Size(420, 594);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, p = sheetPages[kind];
    final (title, how) = switch (kind) {
      'tab' => switch (page) {
        0 => (t('جدولي الأسبوعي', 'My week'), t('ألون الدائرة عندما أنهي عملي في ذلك اليوم.', 'I colour the circle when I have done it that day.')),
        1 => (t('روتيني اليومي', 'My day'), t('أضع علامة في المربع عندما أنهي كل عمل.', 'I tick the box when each thing is done.')),
        _ => (
          t('جدول صيام رمضان', 'My Ramadan fasting'),
          t(
            'ألون الهلال كله إذا صمت اليوم كله، ونصفه إذا صمت بعض اليوم.',
            'I colour the whole crescent for a full day of fasting, and half of it for part of a day.',
          ),
        ),
      },
      _ => ('', p == null ? t('أكتب فوق النقاط.', 'I write over the dots.') : t(p[page].$3, p[page].$4)),
    };
    TextStyle st(double z, [FontWeight w = FontWeight.w400]) =>
        TextStyle(fontFamily: 'Readex', fontSize: z, fontWeight: w, color: const Color(0xFF222222), height: 1.4);
    final name = s.name.isEmpty ? '____________' : s.name;
    return Container(
      width: size.width,
      height: size.height,
      color: Colors.white,
      child: Stack(
        children: [
          if (kind != 'tab') Positioned.fill(child: Image.asset('assets/sheets/$kind$page.webp', fit: BoxFit.fill, gaplessPlayback: true)),
          Positioned(
            top: 14,
            left: 26,
            right: 26,
            height: 17,
            child: FittedBox(child: Text('${t('ربيع: تعلم والعب', 'Rabee: Learn and Play')}  ·  ${t('الاسم', 'Name')}: $name', style: st(12, FontWeight.w600))),
          ),
          Positioned(
            top: 32,
            left: 26,
            right: 26,
            height: 14,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(how, style: st(10)),
            ),
          ),
          if (kind == 'tab')
            Positioned.fill(
              top: 54,
              left: 24,
              right: 24,
              bottom: 22,
              child: Column(
                children: [
                  Text(title, style: disp(24, h: 1.3)),
                  const SizedBox(height: 6),
                  Expanded(
                    child: switch (page) {
                      0 => _Week(app),
                      1 => _Routine(app),
                      _ => _Fasting(app),
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const _line = Color(0xFF9AA7B2);

/// A row of prayers and habits against the seven days, each day a circle to colour.
class _Week extends StatelessWidget {
  const _Week(this.app);
  final App app;
  @override
  Widget build(BuildContext context) {
    final t = app.t, s = app.store, plan = s.plan ?? const <List<String>>[];
    final days = s.isAr ? ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'] : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final rows = <(Widget, String)>[
      for (var i = 1; i < 6; i++) (Image.asset(img(daySlots[i].$3)), t('صلاة ${daySlots[i].$1}', '${daySlots[i].$2} prayer')),
      for (final r in weekHabits)
        if (!app.store.habitHidden(r.$1)) (Image.asset(img(r.$2)), t(r.$3, r.$4)),
      for (final id in s.ownIds.where((id) => plan.any((x) => x.contains('@$id'))).take(4)) (OwnPic(s.ownPicture(id)), s.ownName(id) ?? ''),
      // room to write one's own
      (const SizedBox(), ''),
    ];
    Widget cell(Widget? c, {bool head = false}) => Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: head ? const Color(0xFFEAF4FB) : null,
        border: Border.all(color: _line, width: .6),
      ),
      child: c,
    );
    return Column(
      children: [
        SizedBox(
          height: 26,
          child: Row(
            children: [
              Expanded(flex: 13, child: cell(null, head: true)),
              for (final d in days)
                Expanded(
                  flex: 5,
                  child: cell(FittedBox(child: Text(d, style: disp(12, h: 1.3))), head: true),
                ),
            ],
          ),
        ),
        for (final r in rows)
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 13,
                  child: cell(
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                      child: Row(
                        children: [
                          SizedBox(width: 26, child: r.$1),
                          const SizedBox(width: 4),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(r.$2, style: disp(13, w: FontWeight.w600, h: 1.3)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                for (var d = 0; d < 7; d++)
                  Expanded(
                    flex: 5,
                    child: cell(
                      Padding(
                        padding: const EdgeInsets.all(5),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF555555), width: 1.1),
                            ),
                          ),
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

/// The six times of the day with what the child planned, or a ready day.
class _Routine extends StatelessWidget {
  const _Routine(this.app);
  final App app;
  @override
  Widget build(BuildContext context) {
    final t = app.t, s = app.store, mine = s.plan, plan = mine == null || mine.every((x) => x.isEmpty) ? readyDay : mine;
    return Column(
      children: [
        for (final i in dayOrder)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: _line, width: 1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAF4FB),
                      borderRadius: BorderRadiusDirectional.horizontal(start: Radius.circular(13)),
                    ),
                    child: Column(
                      children: [
                        Expanded(child: Image.asset(img(daySlots[i].$3))),
                        FittedBox(child: Text(t(daySlots[i].$1, daySlots[i].$2), style: disp(14, h: 1.3))),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, c) {
                        final l = plan[i].where((k) => dayItems.containsKey(k) || (k.startsWith('@') && s.ownName(k.substring(1)) != null)).take(10).toList();
                        final cols = l.length < 6 ? max(4, l.length) : (l.length + 1) ~/ 2,
                            rows = l.length > cols ? 2 : 1,
                            w = (c.maxWidth - 6) / cols,
                            h = (c.maxHeight - 4) / rows;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                          child: Wrap(
                            children: [
                              for (final k in l)
                                SizedBox(
                                  width: w,
                                  height: h - .1,
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  border: Border.all(color: const Color(0xFF555555), width: 1.1),
                                                  borderRadius: BorderRadius.circular(3),
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              Flexible(child: k.startsWith('@') ? OwnPic(s.ownPicture(k.substring(1))) : Image.asset(img(dayItems[k]!.$3))),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: rows == 1 ? 24 : 15,
                                          child: FitText(
                                            _title(k, i),
                                            lines: rows == 1 ? 2 : 1,
                                            max: 11,
                                            min: 5,
                                            style: (z) => disp(z, w: FontWeight.w600, h: 1.15),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _title(String k, int slot) {
    if (k == 'pray' && slot > 0) return app.t('أصلي ${daySlots[slot].$1}', 'Pray ${daySlots[slot].$2}');
    final x = dayItems[k];
    return x == null ? app.store.ownName(k.substring(1)) ?? '' : app.t(x.$1, x.$2);
  }
}

/// Thirty crescents to colour.
class _Fasting extends StatelessWidget {
  const _Fasting(this.app);
  final App app;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 62,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final p in ['r/rm-suhoor', 'r/rm-iftar', 'r/rm-taraweeh']) Image.asset(img(p)),
          ],
        ),
      ),
      const SizedBox(height: 6),
      for (var r = 0; r < 6; r++)
        Expanded(
          child: Row(
            children: [
              for (var c = 1; c <= 5; c++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      border: Border.all(color: _line, width: 1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                            child: CustomPaint(painter: _Crescent()),
                          ),
                        ),
                        PositionedDirectional(top: 2, start: 7, child: Text(app.store.num(r * 5 + c), style: disp(15, h: 1.3))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

class _Crescent extends CustomPainter {
  @override
  void paint(Canvas canvas, Size z) {
    final r = min(z.width, z.height) * .44, c = z.center(Offset.zero);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()..addOval(Rect.fromCircle(center: c + Offset(r * .5, -r * .12), radius: r * .8)),
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF333333);
    canvas.drawPath(moon, pen);
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5, q = r * (i.isOdd ? .13 : .27), p = c + Offset(r * .62 + cos(a) * q, -r * .1 + sin(a) * q);
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(star..close(), pen);
  }

  @override
  bool shouldRepaint(_Crescent old) => false;
}
