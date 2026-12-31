import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'printables.dart' show printPage;

/// Opens the certificate of [surah], once it is memorized.
VoidCallback? paperOf(BuildContext context, Surah surah) =>
    App.read(context).store.memorized(surah.id) ? () => Navigator.push(context, rise<void>(CertificateScreen(surah: surah))) : null;

const _months = [
  ('كانون الثاني', 'January'),
  ('شباط', 'February'),
  ('آذار', 'March'),
  ('نيسان', 'April'),
  ('أيار', 'May'),
  ('حزيران', 'June'), //
  ('تموز', 'July'),
  ('آب', 'August'),
  ('أيلول', 'September'),
  ('تشرين الأول', 'October'),
  ('تشرين الثاني', 'November'),
  ('كانون الأول', 'December'),
];

/// The certificate of a memorized surah, to look at and to print.
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key, required this.surah});
  final Surah surah;
  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  final _paper = GlobalKey();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      App.read(context).sound.fx(Fx.clap);
      App.read(context).teacher.say(['بارك الله فيك']);
    });
  }

  Future<void> _print() async {
    if (_busy || !await askParents(context) || !mounted) return;
    final app = App.read(context);
    setState(() => _busy = true);
    try {
      final im = await (_paper.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
      final png = (await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      im.dispose();
      await printPage(png, app.t('شهادة ${app.store.name}', 'Certificate of ${app.store.name}'));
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
    final app = App.of(context), t = app.t;
    return Scaffold(
      body: Sky(
        place: 'sc-sky',
        child: Stack(
          children: [
            const Positioned.fill(child: Confetti(count: 70)),
            SafeArea(
              child: Column560(
                max: 760,
                child: Column(
                  children: [
                    TopBar(title: t('شهادتي', 'My certificate')),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: FittedBox(
                            child: RepaintBoundary(key: _paper, child: _sheet(app)),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: BigButton(text: t('اطبع الشهادة', 'Print it'), picture: 'n/ic-print', onTap: _busy ? null : _print),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheet(App app) {
    final s = app.store, t = app.t, d = DateTime.parse(s.today), m = _months[d.month - 1];
    Widget corner(Alignment a) => Align(
      alignment: a,
      child: Padding(padding: const EdgeInsets.all(7), child: Image.asset(img('r/ui-star'), width: 32, height: 32)),
    );
    Widget line(String x, double h, TextStyle Function(double) style, double max) => SizedBox(
      height: h,
      child: FitText(x, lines: 1, max: max, min: 12, style: style),
    );
    return Container(
      width: 460,
      height: 620,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffffedbc), mushaf, Color(0xfffffdf6), Color(0xffffedbc)],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFC9971F), width: 8),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold, width: 2),
              ),
            ),
          ),
          for (final a in [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight]) corner(a),
          Padding(
            padding: const EdgeInsets.fromLTRB(36, 24, 36, 22),
            child: Column(
              children: [
                line(t('شهادة حفظ', 'Memorization certificate'), 66, (z) => disp(z, color: indigo), 46),
                line(t(s.bg('يشهد تطبيق ربيع أن البطل', 'يشهد تطبيق ربيع أن البطلة'), 'Rabee certifies that'), 32, (z) => txt(z, color: mute, h: 1.3), 21),
                DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(36), color: indigo),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: line(s.name, 72, (z) => disp(z, color: const Color(0xffffde78), h: 1.3), 50),
                  ),
                ),
                line(t(s.bg('أتم حفظ', 'أتمت حفظ'), 'has memorized'), 34, (z) => txt(z, h: 1.3), 22),
                line(t('سورة ${widget.surah.ar}', 'Surah ${widget.surah.en}'), 62, (z) => disp(z, color: const Color(0xFF0B7A5E), h: 1.3), 40),
                Stars(s.stars(widget.surah.id), size: 46),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Hero3(look: s.look, height: 184),
                      Image.asset(img('n/badge-trophy'), width: 86, height: 86),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                line(t('بارك الله فيك وزادك من فضله', 'May Allah bless you and give you more'), 30, (z) => disp(z, w: FontWeight.w600, h: 1.3), 19),
                line('${s.num(d.day)} ${t(m.$1, m.$2)} ${s.num(d.year)}', 26, (z) => txt(z, color: mute, h: 1.3), 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
