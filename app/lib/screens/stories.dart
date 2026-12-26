import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';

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
    final app = App.of(context), t = app.t, s = app.store, st = app.content.stories, co = app.content.companions;
    int firstNew(int n, bool Function(int) read) {
      for (var i = 0; i < n; i++) {
        if (!read(i)) return i;
      }
      return 0;
    }

    void open(int i) => Navigator.push(context, rise<void>(_comp ? BookScreen.companion(i) : BookScreen.story(i)));
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 900,
            child: Column(
              children: [
                TopBar(title: t('القصص', 'Stories')),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                  child: Row(
                    children: [
                      for (final c in [false, true])
                        Expanded(
                          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _shelf(app, c)),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Pages(
                    key: ValueKey(_comp),
                    count: _comp ? co.length : st.length,
                    first: _comp ? firstNew(co.length, s.companionRead) : firstNew(st.length, s.storyRead),
                    tile: isShort(context) ? const Size(130, 120) : const Size(160, 160),
                    maxCols: 4,
                    item: (_, i) => _comp
                        ? Cover(picture: co[i].picture(0), title: t(co[i].title, co[i].en), done: s.companionRead(i), onTap: () => open(i))
                        : Cover(picture: st[i].picture(0, s.girl), title: st[i].title, done: s.storyRead(i), onTap: () => open(i)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shelf(App app, bool c) {
    final on = c == _comp, label = c ? app.t('قصص الصحابة', 'Companions') : app.t(app.store.bg('أنا البطل', 'أنا البطلة'), 'I am the hero');
    return Press(
      label: label,
      onTap: () => setState(() => _comp = c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: isShort(context) ? 56 : 70,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: on ? app.world.acc : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Image.asset(img(c ? 'r/pr-1' : 'r/ch-${app.store.look}-h'), width: isShort(context) ? 36 : 48),
            const SizedBox(width: 6),
            Expanded(child: FitText(label, lines: 2, max: 22, min: 11, style: (s) => disp(s, h: 1.3))),
          ],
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
  late final _s = widget.companion ? null : _app.content.stories[widget.index];
  late final _c = widget.companion ? _app.content.companions[widget.index] : null;
  int _p = 0, _turn = 0;
  bool _on = false, _end = false;

  int get _n => _s?.length ?? _c!.pages.length;
  String _pic(int p) => _s?.picture(p, _girl) ?? _c!.picture(p);
  (String, double, double)? get _voice => _s?.voice(_p, _girl);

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

  Widget _page(App app) {
    final t = app.t, short = isShort(context), last = _p == _n - 1;
    return Column(
      children: [
        TopBar(title: _s?.title ?? t(_c!.title, _c.en)),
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
                      child: Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 0), child: Framed(_pic(_p))),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: _on ? app.world.acc : Colors.white, width: 4),
                          boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 14, offset: const Offset(0, 5))],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: FitText(_s?.page(_p, _girl) ?? _c!.pages[_p], dir: TextDirection.rtl, max: 27, style: (z) => txt(z, h: 1.65)),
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
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Arrow(next: false, size: short ? 58 : 74, onTap: _p == 0 ? null : () => _turnTo(_p - 1)),
              if (_voice != null)
                RoundPic(
                  picture: _on ? 'r/ui-pause' : 'r/ui-play',
                  size: short ? 64 : 84,
                  label: _on ? t('توقف', 'Pause') : t('احكي لي القصة', 'Tell me the story'),
                  onTap: _on ? _pause : _read,
                ),
              last
                  ? Pulse(
                      on: !_on,
                      child: RoundPic(picture: 'r/ui-check', size: short ? 58 : 74, label: t('انتهيت', 'Finished'), onTap: () => _turnTo(_n)),
                    )
                  : Arrow(next: true, size: short ? 58 : 74, onTap: () => _turnTo(_p + 1)),
            ],
          ),
        ),
      ],
    );
  }
}
