import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/album.dart';
import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/sticker.dart';
import 'own.dart' show fieldLook;
import 'scenes.dart';

const _per = 4;

/// "My stickers": an album whose stickers carry the names of what the child achieved, and scenes to stick on.
class StickersScreen extends StatefulWidget {
  const StickersScreen({super.key, this.scenes = false});

  /// Opens at the scenes.
  final bool scenes;
  @override
  State<StickersScreen> createState() => _StickersState();
}

class _StickersState extends State<StickersScreen> {
  late final App _app = App.read(context);
  late bool _scenes = widget.scenes;
  final _c = PageController();
  int _at = 0, _new = -1;

  int get _pages => max(1, (_app.store.album.length / _per).ceil());

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go(int p) => _c.animateToPage(p, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);

  Future<void> _add() async {
    final at = await Navigator.push(context, rise<int>(const AddStickerScreen()));
    if (at == null || !mounted) return;
    setState(() => _new = at);
    _app.sound.fx(Fx.clap);
    _app.teacher.praise();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _c.hasClients) _go(at ~/ _per);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context), z = short ? 48.0 : 56.0;
    return Scaffold(
      body: Sky(
        place: 'br-room-nt',
        child: SafeArea(
          child: Stack(
            children: [
              Column560(
                child: Column(
                  children: [
                    TopBar(
                      title: t('ملصقاتي', 'My stickers'),
                      end: Semantics(
                        label: t('${s.num(s.album.length)} في الدفتر', '${s.album.length} in the album'),
                        excludeSemantics: true,
                        child: Container(
                          height: z - 6,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: paper,
                            border: Border.all(color: goldLine, width: 2),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            children: [
                              Image.asset(img('r/sk-star'), width: z * .5),
                              const SizedBox(width: 5),
                              Text(s.num(s.album.length), style: disp(short ? 18 : 21, h: 1.2)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                      child: Row(
                        children: [
                          for (final (on, pic, name) in [
                            (false, 'r/st-trophy', t('إنجازاتي', 'My achievements')),
                            (true, 'r/st-bus', t('مشاهد ألصق عليها', 'Sticker scenes')),
                          ]) ...[
                            if (on) const SizedBox(width: 8),
                            Expanded(
                              child: PicTab(picture: pic, text: name, on: _scenes == on, onTap: () => setState(() => _scenes = on)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(child: _scenes ? const ScenesList() : _album(app, short)),
                  ],
                ),
              ),
              if (_new >= 0 && !_scenes) Positioned.fill(child: Confetti(key: ValueKey(_new))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _album(App app, bool short) {
    final t = app.t, s = app.store, pages = _pages, at = min(_at, pages - 1), wait = s.stickersToPlace, papers = app.content.album.papers;
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _c,
            itemCount: pages,
            onPageChanged: (p) => setState(() => _at = p),
            // the page turns on its rings
            itemBuilder: (_, p) => AnimatedBuilder(
              animation: _c,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                child: _Page(at: p, fresh: _new, onAdd: _add, onOpen: _open),
              ),
              builder: (_, page) {
                final d = _c.position.haveDimensions ? (p - (_c.page ?? 0)).clamp(-1.0, 1.0) : 0.0;
                return Transform(
                  alignment: AlignmentDirectional.centerStart.resolve(Directionality.of(context)),
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, .0008)
                    ..rotateY(d * (app.store.isAr ? -.9 : .9)),
                  child: page,
                );
              },
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Arrow(next: false, size: short ? 46 : 54, label: t('الصفحة السابقة', 'Previous page'), onTap: at > 0 ? () => _go(at - 1) : null),
            const SizedBox(width: 12),
            Press(
              label: t('لون الصفحة', 'Page colour'),
              onTap: () => s.nextPaper(at, papers.length),
              child: Container(
                height: short ? 44 : 52,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: paper,
                  border: Border.all(color: goldLine, width: 2),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  children: [
                    Image.asset(img('r/rt-draw'), width: short ? 28 : 34),
                    const SizedBox(width: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: papers[s.paperOf(at) % papers.length].$2,
                        border: Border.all(color: ink.withValues(alpha: .12), width: 2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${t('الصفحة', 'Page')} ${s.of(at + 1, pages)}', style: disp(short ? 16 : 18, w: FontWeight.w600, h: 1.2)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Arrow(next: true, size: short ? 46 : 54, label: t('الصفحة التالية', 'Next page'), onTap: at < pages - 1 ? () => _go(at + 1) : null),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, short ? 8 : 14),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Pulse(
                on: wait > 0,
                child: BigButton(
                  height: short ? 56 : 72,
                  picture: wait > 0 ? 'r/ui-gift' : 'r/ui-plus',
                  text: wait > 0 ? t('لديك ملصق جديد', 'You have a new sticker') : t('ألصق إنجازا جديدا', 'Add a new achievement'),
                  sub: wait > 0 ? t('ماذا أنجزت؟', 'What did you achieve?') : null,
                  onTap: _add,
                ),
              ),
              if (wait > 0) PositionedDirectional(top: -8, start: 4, child: CountDot(wait)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _open(int i) async {
    final app = _app, t = app.t, e = app.store.album[i], d = e.day == null ? null : DateTime.tryParse(e.day!);
    Widget small(BuildContext c, String pic, String text, String answer) => Expanded(
      child: Press(
        label: text,
        onTap: () => Navigator.pop(c, answer),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: const Color(0xFFE6EEF5), borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              Image.asset(img(pic), width: 34, height: 34),
              const SizedBox(width: 6),
              Expanded(
                child: FitText(text, lines: 2, max: 17, min: 9, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
              ),
            ],
          ),
        ),
      ),
    );
    final what = await showDialog<String>(
      context: context,
      barrierColor: ink.withValues(alpha: .5),
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Column560(
          max: 380,
          child: Panel(
            color: app.world.bg1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Floaty(child: CutPic(e.picture, size: isShort(c) ? 130 : 170, rim: 5)),
                ),
                Text(nameOf(app, e), textAlign: TextAlign.center, style: disp(24)),
                if (d != null) Text(dayWords(app, d), style: txt(16, color: mute)),
                const SizedBox(height: 12),
                BigButton(text: t('ما أجمله!', 'Lovely!'), picture: 'r/sk-heart', height: 62, onTap: () => Navigator.pop(c)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    small(c, 'r/ui-repeat', t('غير الملصق', 'Change the picture'), 'change'),
                    if (e.own) ...[const SizedBox(width: 10), small(c, 'r/ui-eraser', t('أزله', 'Remove'), 'remove')],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (what == 'remove') {
      app.store.removeSticker(i);
      setState(() => _new = -1);
    }
    if (what == 'change') {
      final k = await Navigator.push(context, rise<String>(PickPicture(name: nameOf(app, e))));
      if (k == null || !mounted) return;
      app.store.changeSticker(i, k);
      app.sound.fx(Fx.ok);
      setState(() => _new = -1);
    }
  }
}

String nameOf(App app, AlbumSticker e) => e.name ?? app.t('أتممت ورد يومي', 'I finished my portion');

const _months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const _monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
String dayWords(App app, DateTime d) => '${app.store.num(d.day)} ${app.t(_months[d.month - 1], _monthsEn[d.month - 1])}';

/// A number in a red circle: so many are waiting.
class CountDot extends StatelessWidget {
  const CountDot(this.n, {super.key, this.size = 30});
  final int n;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minWidth: size),
    height: size,
    padding: EdgeInsets.symmetric(horizontal: size * .2),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0xFFE5484D),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: Colors.white, width: size * .1),
    ),
    child: Text(App.of(context).store.num(n), style: disp(size * .52, color: Colors.white, h: 1.1)),
  );
}

/// One page of the album: coloured paper with rings, and four stickers.
class _Page extends StatelessWidget {
  const _Page({required this.at, required this.fresh, required this.onAdd, required this.onOpen});
  final int at, fresh;
  final VoidCallback onAdd;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), l = app.store.album, papers = app.content.album.papers, p = papers[app.store.paperOf(at) % papers.length];
    Widget cell(int i) {
      if (i >= l.length) {
        return Press(
          label: app.t('ألصق إنجازا', 'Add an achievement'),
          onTap: onAdd,
          child: CustomPaint(
            painter: Dashes(p.$2),
            child: Container(
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .3), borderRadius: BorderRadius.circular(22)),
              alignment: Alignment.center,
              child: FractionallySizedBox(
                widthFactor: .5,
                heightFactor: .5,
                child: Opacity(opacity: i == l.length ? 1 : .38, child: Image.asset(img('r/ui-plus'))),
              ),
            ),
          ),
        );
      }
      final e = l[i], name = nameOf(app, e);
      Widget pic = LayoutBuilder(
        builder: (_, c) => Transform.rotate(
          angle: (i % 3 - 1) * .05,
          child: CutPic(e.picture, size: min(c.maxWidth * .86, c.maxHeight - 14).clamp(20, 190)),
        ),
      );
      if (i == fresh) {
        pic = TweenAnimationBuilder<double>(
          key: ValueKey('new$i'),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: const Interval(.35, 1, curve: Curves.elasticOut),
          builder: (_, v, c) => Opacity(
            opacity: v.clamp(0, 1),
            child: Transform.scale(scale: 2.4 - 1.4 * v, child: c),
          ),
          child: pic,
        );
      }
      return Press(
        label: name,
        onTap: () => onOpen(i),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .88),
            border: Border.all(color: p.$2, width: 1.5),
            boxShadow: [BoxShadow(color: p.$2.withValues(alpha: .6), offset: const Offset(0, 3))],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Expanded(child: Center(child: pic)),
              SizedBox(
                height: isShort(context) ? 38 : 50,
                child: FitText(name, lines: 3, max: 19, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
              ),
            ],
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [p.$2, p.$1, p.$1, Color.lerp(p.$1, Colors.white, .45)!],
          stops: const [0, .13, .87, 1],
        ),
        borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(16), end: Radius.circular(28)),
        border: Border(bottom: BorderSide(color: p.$2, width: 6)),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 24,
            decoration: BoxDecoration(
              color: indigo.withValues(alpha: .74),
              borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(16)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < 7; i++)
                  Container(
                    width: 22,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xffeca44a), Color(0xfffffac4), Color(0xffcf7630)],
                      ),
                      boxShadow: const [BoxShadow(color: ink, offset: Offset(0, 3))],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(isShort(context) ? 8 : 12),
              child: FillGrid(count: _per, cols: 2, gap: isShort(context) ? 8 : 12, tall: 1.5, item: (i) => cell(at * _per + i)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A dashed frame around an empty place.
class Dashes extends CustomPainter {
  const Dashes(this.color, {this.radius = 22, this.width = 3});
  final Color color;
  final double radius, width;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(width / 2), Radius.circular(radius)));
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 15) {
        canvas.drawPath(m.extractPath(d, d + 8), p);
      }
    }
  }

  @override
  bool shouldRepaint(Dashes old) => old.color != color;
}

enum _Step { what, surah, words, time, picture }

/// A new sticker in two or three touches: what was achieved, for how long, which picture. Gives its place in the album.
class AddStickerScreen extends StatefulWidget {
  const AddStickerScreen({super.key});
  @override
  State<AddStickerScreen> createState() => _AddState();
}

class _AddState extends State<AddStickerScreen> {
  final _words = TextEditingController();
  _Step _step = _Step.what;
  Achievement? _a;
  String _name = '';

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  _Step _after(Achievement a) => switch (a.kind) {
    'q' => _Step.surah,
    'w' => _Step.words,
    't' => _Step.time,
    _ => _Step.picture,
  };

  void _to(_Step s) => setState(() => _step = s);

  void _back() {
    if (_step == _Step.what) return Navigator.pop(context);
    final before = _step == _Step.picture ? _after(_a!) : _Step.what;
    _to(before == _Step.picture ? _Step.what : before);
  }

  void _typed() {
    final v = _words.text.trim();
    if (v.isEmpty) return;
    _name = v;
    FocusScope.of(context).unfocus();
    _to(_Step.picture);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, what = t('ماذا أنجزت؟', 'What did you achieve?');
    final (title, body) = switch (_step) {
      _Step.what => (what, _what(app)),
      _Step.surah => (t('أي سورة حفظت؟', 'Which surah?'), _surahs(app)),
      _Step.words => (what, _own(app)),
      _Step.time => (achieved(app, _a!), _time(app)),
      _Step.picture => (
        t('اختر الملصق', 'Choose the sticker'),
        PictureChooser(name: _name, onPick: (k) => Navigator.pop(context, app.store.addSticker(k, _name))),
      ),
    };
    return PopScope(
      canPop: _step == _Step.what,
      onPopInvokedWithResult: (did, _) {
        if (!did) _back();
      },
      child: Scaffold(
        body: Sky(
          place: 'br-room-nt',
          child: SafeArea(
            child: Column560(
              child: Column(
                children: [
                  TopBar(title: title, onBack: _back),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: KeyedSubtree(key: ValueKey(_step), child: body),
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

  Widget _what(App app) {
    final known = app.content.surahs.any((s) => app.store.memorized(s.id));
    final l = app.content.album.achievements.where((a) => a.kind != 'q' || known).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: FillGrid(
        count: l.length,
        cols: 3,
        item: (i) => Tile(
          picture: l[i].picture,
          text: achieved(app, l[i]),
          onTap: () {
            _a = l[i];
            _name = achieved(app, _a!);
            _to(_after(_a!));
          },
        ),
      ),
    );
  }

  Widget _surahs(App app) {
    final l = [
      for (final s in app.content.surahs)
        if (app.store.memorized(s.id)) s,
    ];
    return Pages(
      count: l.length,
      tile: const Size(140, 64),
      maxCols: 3,
      tall: .6,
      item: (_, i) {
        final Surah s = l[i];
        return Press(
          label: app.t('سورة ${s.ar}', 'Surah ${s.en}'),
          onTap: () {
            _name = app.t('حفظت سورة ${s.ar}', 'I memorized Surah ${s.en}');
            _to(_Step.picture);
          },
          child: Panel(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            radius: 22,
            child: Row(
              children: [
                Image.asset(img('r/hb-quran'), width: 38, height: 38),
                const SizedBox(width: 6),
                Expanded(
                  child: FitText(app.t(s.ar, s.en), lines: 1, max: 24, min: 10, style: (z) => disp(z, w: FontWeight.w600, h: 1.25)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _own(App app) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Panel(
          child: Column(
            children: [
              Text(app.t('اكتب إنجازك', 'Write what you achieved'), style: disp(22, w: FontWeight.w600)),
              const SizedBox(height: 10),
              TextField(
                controller: _words,
                autofocus: true,
                maxLength: 40,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _typed(),
                style: disp(22, w: FontWeight.w600),
                decoration: fieldLook(app, app.t('اكتب هنا', 'Write here')),
              ),
              const SizedBox(height: 4),
              ListenableBuilder(
                listenable: _words,
                builder: (_, _) =>
                    BigButton(text: app.t('التالي', 'Next'), picture: 'r/ui-check', height: 62, onTap: _words.text.trim().isEmpty ? null : _typed),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _time(App app) {
    final l = app.content.album.times, t = app.t;
    const days = [1, 3, 7, 14, 30];
    void pick(StickerTime d) {
      _name = '${achieved(app, _a!)}${d.addAr.isEmpty ? '' : ' ${t(d.addAr, d.addEn)}'}';
      _to(_Step.picture);
    }

    Widget button(int i) => Press(
      label: t(l[i].ar, l[i].en),
      onTap: () => pick(l[i]),
      child: Panel(
        color: i == 0 ? app.world.acc : Colors.white,
        padding: const EdgeInsets.all(8),
        radius: 24,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: FitText(t(l[i].ar, l[i].en), hug: true, lines: 1, max: 24, min: 12, style: (z) => disp(z, h: 1.25))),
            const SizedBox(height: 4),
            // a star for each day
            SizedBox(
              width: 116,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 1,
                children: [for (var d = 0; d < days[i]; d++) Image.asset(img('r/ui-star'), width: days[i] > 14 ? 10.5 : (days[i] > 3 ? 15 : 26))],
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        children: [
          Expanded(flex: 3, child: Floaty(child: Image.asset(stickerImg(_a!.picture)))),
          Text(t('كم مدة؟', 'For how long?'), style: disp(28)),
          const SizedBox(height: 8),
          Expanded(
            flex: 2,
            child: SizedBox(width: double.infinity, child: button(0)),
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 5,
            child: FillGrid(count: l.length - 1, cols: 2, gap: 10, item: (i) => button(i + 1)),
          ),
        ],
      ),
    );
  }
}

/// A picture with its word, to touch.
class Tile extends StatelessWidget {
  const Tile({super.key, required this.picture, required this.text, required this.onTap});
  final String picture, text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Press(
    label: text,
    onTap: onTap,
    child: Panel(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 3),
      radius: 22,
      child: Column(
        children: [
          Expanded(flex: 3, child: Image.asset(stickerImg(picture))),
          const SizedBox(height: 2),
          Expanded(
            flex: 2,
            child: FitText(text, lines: 3, max: 18, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
          ),
        ],
      ),
    ),
  );
}

/// Nine families of stickers, and the twelve of the chosen one.
class PictureChooser extends StatefulWidget {
  const PictureChooser({super.key, required this.name, required this.onPick});
  final String name;
  final ValueChanged<String> onPick;
  @override
  State<PictureChooser> createState() => _ChooserState();
}

class _ChooserState extends State<PictureChooser> {
  int _f = 0;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), l = app.content.album.families, f = l[_f], short = isShort(context), wide = MediaQuery.sizeOf(context).width >= 600;
    Widget family(int i) => Press(
      label: app.t(l[i].ar, l[i].en),
      onTap: () => setState(() => _f = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(3, 3, 3, 1),
        decoration: BoxDecoration(
          color: i == _f ? sun : paper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: Column(
          children: [
            Expanded(child: Image.asset(stickerImg(l[i].icon))),
            SizedBox(
              height: short ? 18 : 22,
              child: FitText(app.t(l[i].ar, l[i].en), lines: 1, max: 15, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
            ),
          ],
        ),
      ),
    );
    Widget row(int from, int to) => SizedBox(
      height: short ? 56 : 72,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = from; i < to; i++)
            Expanded(
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: family(i)),
            ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(10, 0, 10, short ? 8 : 14),
      child: Column(
        children: [
          SizedBox(
            height: short ? 28 : 40,
            child: FitText(widget.name, lines: 1, max: 23, min: 11, style: (z) => white(z, w: FontWeight.w600, h: 1.25)),
          ),
          if (wide) row(0, l.length) else ...[row(0, 5), const SizedBox(height: 6), row(5, l.length)],
          SizedBox(height: short ? 8 : 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: LayoutBuilder(
                key: ValueKey(_f),
                builder: (_, c) => FillGrid(
                  count: f.pictures.length,
                  cols: c.maxHeight < c.maxWidth * 1.05 ? 4 : 3,
                  tall: 1.1,
                  item: (i) => Press(
                    label: app.t('ملصق ${app.store.num(i + 1)}', 'Sticker ${i + 1}'),
                    fx: Fx.pop,
                    onTap: () => widget.onPick(f.pictures[i]),
                    child: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, paper]),
                        border: Border.all(color: goldLine, width: 2),
                        boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 3))],
                      ),
                      child: CutPic(f.pictures[i], size: 400, rim: 2.5),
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

/// Another picture for a sticker of the album.
class PickPicture extends StatelessWidget {
  const PickPicture({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Sky(
      place: 'br-room-nt',
      child: SafeArea(
        child: Column560(
          child: Column(
            children: [
              TopBar(title: App.of(context).t('اختر الملصق', 'Choose the sticker')),
              Expanded(
                child: PictureChooser(name: name, onPick: (k) => Navigator.pop(context, k)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
