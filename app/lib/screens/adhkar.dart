import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/store.dart';
import '../core/theme.dart';
import 'after.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';

/// Adhkar one at a time: listen, say it, press. Five complete the day.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});
  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  late final App _app = App.read(context);
  late final bool _evening = _app.store.evening;
  late final List<Dhikr> _list = [...(_evening ? _app.content.evening : _app.content.morning), ..._app.content.tasbih];
  late int _at = _next(-1);
  bool _playing = false, _heard = false, _win = false, _moving = false;
  int _turn = 0;

  Dhikr get _d => _list[_at];

  /// The next one that was not said yet, or simply the next one.
  int _next(int from) {
    for (var k = 1; k <= _list.length; k++) {
      final i = (from + k) % _list.length;
      if (!_app.store.dhikrDone(_list[i])) return i;
    }
    return (from + 1) % _list.length;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    _turn++;
    _app.sound.stop();
    super.dispose();
  }

  Future<void> _play() async {
    final my = ++_turn, v = _d.voice;
    setState(() {
      _heard = v == null;
      _playing = v != null;
    });
    if (v == null) return;
    await _app.sound.voice(v);
    if (!mounted || my != _turn) return;
    setState(() {
      _playing = false;
      _heard = true;
    });
  }

  void _stop() {
    _turn++;
    _app.sound.stop();
    setState(() => _playing = false);
  }

  void _go(int to) {
    _stop();
    setState(() => _at = to % _list.length);
    _play();
  }

  Future<void> _said() async {
    if (_moving) return;
    final reached = _app.store.sayDhikr(_d, _app.content);
    if (!_app.store.dhikrDone(_d)) return;
    _stop();
    _app.sound.fx(Fx.ok);
    setState(() => _moving = true);
    if (!reached) unawaited(_app.teacher.praise());
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() {
      _moving = false;
      _win = reached;
    });
    if (!reached) _go(_next(_at));
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            child: _win
                ? WinView(
                    title: t('ما شاء الله يا ${s.name}', 'Masha Allah ${s.name}'),
                    sub: s.playOpen
                        ? t('أكملت أذكارك، والألعاب مفتوحة الآن', 'Your adhkar are done, and the games are open')
                        : t('أكملت أذكار اليوم', 'Today\'s adhkar are done'),
                    lines: const ['ما شاء الله', 'بارك الله فيك'],
                    button: t('تم', 'Done'),
                    buttonPicture: 'r/ui-check',
                    onTap: () => Navigator.pop(context),
                  )
                : _one(app),
          ),
        ),
      ),
    );
  }

  Widget _one(App app) {
    final t = app.t, s = app.store, short = isShort(context), five = s.adhkarDone(app.content).clamp(0, AppStore.adhkarADay);
    final verse = _d.id.contains('kursi') || _d.id.contains('q11'), n = s.dhikrSaid(_d.id).clamp(0, _d.need);
    return Column(
      children: [
        TopBar(
          title: _evening ? t('أذكار المساء', 'Evening adhkar') : t('أذكار الصباح', 'Morning adhkar'),
          end: Image.asset(img(_evening ? 'r/pr-3' : 'r/pr-0'), width: short ? 48 : 56),
        ),
        Semantics(
          label: '${s.num(five)} / ${s.num(AppStore.adhkarADay)}',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _side('r/rt-pray', t('بعد الصلاة', 'After prayer'), short, const AfterScreen()),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [for (var i = 0; i < AppStore.adhkarADay; i++) WinStar(on: i < five, size: short ? 34 : 44)],
                  ),
                ),
              ),
              // the sunnahs of Friday are shown on Friday only
              if (s.isFriday) _side('r/pr-1', t('سنن الجمعة', 'Friday'), short, const FridayScreen()),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (c, a) => ScaleTransition(
                scale: Tween(begin: .92, end: 1.0).animate(a),
                child: FadeTransition(opacity: a, child: c),
              ),
              child: AnimatedContainer(
                key: ValueKey(_d.id),
                duration: const Duration(milliseconds: 260),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: mushaf,
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: _playing ? app.world.acc : Colors.white, width: 5),
                  boxShadow: [BoxShadow(color: ink.withValues(alpha: .12), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: FitText(
                        _d.text,
                        dir: TextDirection.rtl,
                        max: 44,
                        style: (z) => verse ? ayah(z) : disp(z, w: FontWeight.w600, h: 1.75),
                      ),
                    ),
                    if (_d.need > 1) ...[const SizedBox(height: 6), _beads(app, n)],
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Pulse(
            on: _heard,
            child: BigButton(text: t('قلتها', 'I said it'), picture: 'r/ui-check', height: short ? 62 : 82, color: const Color(0xFF2E9E2A), onTap: _said),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, short ? 8 : 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Arrow(next: false, size: short ? 52 : 62, onTap: () => _go(_at + _list.length - 1)),
              RoundPic(
                picture: _playing ? 'r/ui-pause' : 'r/ui-ear',
                size: short ? 58 : 72,
                label: _playing ? t('توقف', 'Pause') : t('استمع', 'Listen'),
                onTap: _d.voice == null
                    ? null
                    : _playing
                    ? _stop
                    : _play,
              ),
              Arrow(next: true, size: short ? 52 : 62, onTap: () => _go(_at + 1)),
            ],
          ),
        ),
      ],
    );
  }

  /// A small door at the side to the other adhkar.
  Widget _side(String pic, String name, bool short, Widget to) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Press(
      label: name,
      onTap: () {
        _stop();
        Navigator.push(context, rise<void>(to));
      },
      child: Container(
        width: short ? 58 : 70,
        height: short ? 48 : 62,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Expanded(child: Image.asset(img(pic))),
            SizedBox(
              height: short ? 16 : 20,
              child: FitText(name, lines: 1, max: 14, min: 7, style: (z) => disp(z, w: FontWeight.w600, h: 1.2)),
            ),
          ],
        ),
      ),
    ),
  );

  /// One bead for each time it is said.
  Widget _beads(App app, int n) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < _d.need; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: i < n ? 26 : 22,
          height: i < n ? 26 : 22,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < n ? good : Colors.white,
            border: Border.all(color: i < n ? goodInk.withValues(alpha: .4) : mushafEdge, width: 3),
          ),
        ),
    ],
  );
}
