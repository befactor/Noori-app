import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../widgets/court.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import '../widgets/timed.dart';

/// Two shelves of picture books: stories with the child as the hero, and stories of the Companions.
class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.companions = false});
  final bool companions;
  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  late bool _comp = widget.companions;

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, st = app.content.storiesIn(s.isAr), co = app.content.companionsIn(s.isAr);
    int firstNew(int n, bool Function(int) read) {
      for (var i = 0; i < n; i++) {
        if (!read(i)) return i;
      }
      return 0;
    }

    void open(int i) => Navigator.push(context, rise<void>(_comp ? BookScreen.companion(i) : BookScreen.story(i)));
    final n = _comp ? co.length : st.length, now = _comp ? firstNew(n, s.companionRead) : firstNew(n, s.storyRead), short = isShort(context);
    String pic(int i) => _comp ? co[i].picture(0) : st[i].picture(0, s.girl);
    String name(int i) => _comp ? co[i].title : st[i].title;
    bool read(int i) => _comp ? s.companionRead(i) : s.storyRead(i);
    final rest = [for (var i = 0; i < n; i++) (now + 1 + i) % n]..remove(now);
    return Timed(
      'stories',
      child: ParentsLeave(
        child: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Sky(
                  place: 'br-room-nt',
                  child: SafeArea(
                    bottom: false,
                    child: Column560(
                      child: Column(
                        children: [
                          TopBar(title: t('القصص', 'Stories')),
                          Picks(
                            at: _comp ? 1 : 0,
                            onPick: (i) => setState(() => _comp = i == 1),
                            items: [('n/ic-stories', t('قصص ربيع', 'Rabee stories')), ('r/br-street', t('قصص الصحابة', 'Companions'))],
                          ),
                          // the next story is ready behind one gold button
                          Expanded(
                            flex: short ? 9 : 11,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              child: Cover(picture: pic(now), title: name(now), done: read(now), big: !short, onTap: () => open(now)),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(12, short ? 2 : 6, 12, 2),
                            child: BigButton(
                              text: t('احكي لي القصة', 'Tell me the story'),
                              picture: 'r/ui-headphones',
                              height: short ? 52 : 70,
                              onTap: () => open(now),
                            ),
                          ),
                          Expanded(
                            flex: 10,
                            child: Pages(
                              key: ValueKey(_comp),
                              count: rest.length,
                              slim: true,
                              tile: short ? const Size(96, 84) : const Size(140, 118),
                              maxCols: 3,
                              item: (_, i) => Cover(picture: pic(rest[i]), title: name(rest[i]), done: read(rest[i]), onTap: () => open(rest[i])),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Dock(at: 2, onGo: (i) => goPlace(context, i)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A picture book: one drawing and a few lines on a page. The recording turns the pages by itself.
class BookScreen extends StatefulWidget {
  const BookScreen.story(this.index, {super.key}) : companion = false;
  const BookScreen.companion(this.index, {super.key}) : companion = true;
  final int index;
  final bool companion;
  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late final App _app = App.read(context);
  late final _girl = _app.store.girl;
  late final _s = widget.companion ? null : _app.content.storiesIn(_app.store.isAr)[widget.index];
  late final _c = widget.companion ? _app.content.companionsIn(_app.store.isAr)[widget.index] : null;
  int _p = 0, _turn = 0;
  bool _on = false, _end = false;

  int get _n => _s?.length ?? _c!.pages.length;
  String _pic(int p) => _s?.picture(p, _girl) ?? _c!.picture(p);
  (String, double, double)? get _voice => _s?.voice(_p, _girl) ?? _c?.voice(_p);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  @override
  void dispose() {
    _turn++;
    _app.sound.stop();
    super.dispose();
  }

  Future<void> _read() async {
    final my = ++_turn;
    if (_p + 1 < _n && mounted) precacheImage(AssetImage(img(_pic(_p + 1))), context);
    final v = _voice;
    if (v == null) return;
    setState(() => _on = true);
    final ok = await _app.sound.voice(v.$1, from: v.$2, to: v.$3);
    if (!mounted || my != _turn) return;
    if (!ok || _p == _n - 1) return setState(() => _on = false);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted || my != _turn) return;
    setState(() => _p++);
    _read();
  }

  void _pause() {
    _turn++;
    _app.sound.stop();
    setState(() => _on = false);
  }

  void _turnTo(int p) {
    final on = _on;
    _pause();
    if (p == _n) {
      _s == null ? _app.store.readCompanion(_c!.i) : _app.store.readStory(_s.i);
      return setState(() => _end = true);
    }
    setState(() => _p = p);
    if (on) _read();
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t;
    return Scaffold(
      body: Sky(
        place: 'br-room-nt',
        child: SafeArea(
          child: Column560(
            child: _end
                ? WinView(
                    title: t(app.store.bg('أنت قارئ رائع', 'أنت قارئة رائعة'), 'Great reading!'),
                    sub: _s?.lesson(_girl) ?? _c!.lesson,
                    picture: 'n/ic-stories',
                    lines: const ['أحسنت', 'بارك الله فيك'],
                    button: t('قصة أخرى', 'Another story'),
                    buttonPicture: 'n/ic-stories',
                    onTap: () => Navigator.pop(context),
                  )
                : _page(app),
          ),
        ),
      ),
    );
  }

  /// The phrase that is being read has a light behind it. Its time is told from its length.
  static List<InlineSpan> _lit(String x, double at) {
    final parts = RegExp(r'[^،,.؟?!؛:]+[،,.؟?!؛:\s"»]*').allMatches(x).map((m) => m[0]!).toList();
    if (parts.join() != x) return [TextSpan(text: x)];
    var end = 0;
    final now = parts.indexWhere((p) => (end += p.length) >= at * x.length);
    return [
      for (final (i, p) in parts.indexed)
        TextSpan(
          text: p,
          style: i == now ? const TextStyle(backgroundColor: Color(0xFFFFE39A)) : null,
        ),
    ];
  }

  Widget _page(App app) {
    final t = app.t, short = isShort(context), last = _p == _n - 1;
    return Column(
      children: [
        TopBar(title: _s?.title ?? _c!.title),
        Expanded(
          child: GestureDetector(
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0, next = app.store.isAr ? v > 200 : v < -200, back = app.store.isAr ? v < -200 : v > 200;
              if (next) _turnTo(_p + 1);
              if (back && _p > 0) _turnTo(_p - 1);
            },
            child: LayoutBuilder(
              builder: (_, box) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: Tween(begin: .95, end: 1.0).animate(a), child: c),
                ),
                child: Column(
                  key: ValueKey(_p),
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight * (short ? .48 : .54)),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                        child: Stack(
                          children: [
                            Framed(_pic(_p)),
                            if (_voice != null)
                              PositionedDirectional(
                                bottom: 12,
                                end: 12,
                                child: Press(
                                  label: _on ? t('توقف', 'Pause') : t('احكي لي القصة', 'Tell me the story'),
                                  onTap: _on ? _pause : _read,
                                  child: Container(
                                    height: short ? 44 : 52,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: paper,
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(color: goldLine, width: 2),
                                    ),
                                    child: Row(
                                      spacing: 6,
                                      children: [
                                        Image.asset(img(_on ? 'r/ui-pause' : 'r/ui-headphones')),
                                        Text(_on ? t('توقف', 'Pause') : t('استمع', 'Listen'), style: disp(18, h: 1.2)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        decoration: BoxDecoration(
                          color: paper,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: _on ? sun : const Color(0xFFFFC85C), width: 4),
                          boxShadow: const [BoxShadow(color: Color(0xFFA4543D), offset: Offset(0, 5))],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ValueListenableBuilder(
                                valueListenable: app.sound.progress,
                                builder: (_, at, _) {
                                  final x = _s?.page(_p, _girl) ?? _c!.pages[_p];
                                  return FitText(x, max: 27, style: (z) => txt(z, h: 1.65), spans: _on ? _lit(x, at) : null);
                                },
                              ),
                            ),
                            if (last && _c != null)
                              Text(
                                '${t('المصدر', 'Source')}: ${_c.source}',
                                textAlign: TextAlign.center,
                                style: txt(13, color: mute, h: 1.4),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Dots(_n, _p)),
        Padding(
          padding: EdgeInsets.fromLTRB(14, 2, 14, short ? 8 : 16),
          child: Row(
            spacing: 10,
            children: [
              if (_p > 0) Arrow(next: false, size: short ? 50 : 60, onTap: () => _turnTo(_p - 1)),
              Expanded(
                child: Pulse(
                  on: last && !_on,
                  child: last
                      ? BigButton(text: t('انتهيت', 'Finished'), picture: 'r/ui-check', height: short ? 56 : 74, onTap: () => _turnTo(_n))
                      : BigButton(text: t('التالي', 'Next'), height: short ? 56 : 74, onTap: () => _turnTo(_p + 1)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
