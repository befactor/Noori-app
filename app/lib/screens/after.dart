import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'ramadan.dart';

/// Offers the adhkar when a prayer of today is ticked, at most once in twenty minutes. A touch beside it closes it.
Future<void> offerAfterPrayer(BuildContext context) async {
  final app = App.read(context), t = app.t;
  await Future<void>.delayed(const Duration(milliseconds: 500));
  if (!context.mounted || ModalRoute.of(context)?.isCurrent != true || !app.store.offerAfter()) return;
  final go = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(img('r/rt-adhkar'), height: isShort(c) ? 110 : 150),
              const SizedBox(height: 6),
              Text(
                t('تقبل الله صلاتك يا ${app.store.name}', 'May Allah accept your prayer, ${app.store.name}'),
                textAlign: TextAlign.center,
                style: disp(24, h: 1.35),
              ),
              const SizedBox(height: 4),
              Text(t('هيا نقول أذكار بعد الصلاة', 'Let us say the adhkar after the prayer'), textAlign: TextAlign.center, style: txt(18, h: 1.4)),
              const SizedBox(height: 14),
              BigButton(text: t('هيا', 'Let us go'), picture: 'r/ui-check', height: 68, onTap: () => Navigator.pop(c, true)),
              const SizedBox(height: 4),
              Press(
                label: t('لاحقا', 'Later'),
                onTap: () => Navigator.pop(c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  child: Text(t('لاحقا', 'Later'), style: disp(19, color: mute)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (go == true && context.mounted) Navigator.push(context, rise<void>(const AfterScreen()));
}

/// The adhkar after the prayer, one at a time; those that are said 33 times have a ring of beads to touch.
class AfterScreen extends StatefulWidget {
  const AfterScreen({super.key});
  @override
  State<AfterScreen> createState() => _AfterState();
}

class _AfterState extends State<AfterScreen> {
  late final App _app = App.read(context);
  late final _list = _app.content.after;
  late int _at = max(0, _list.indexWhere((x) => !_done(x)));
  bool _playing = false, _win = false, _moving = false;
  int _turn = 0;

  AfterDhikr get _d => _list[_at];
  bool _done(AfterDhikr x) => _app.store.afterSaid(x.id) >= x.times;
  bool get _heard => _d.verse || _app.teacher.hears(_d.text, always: true);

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
    if (!mounted || !_heard) return;
    final my = ++_turn, v = _d.voice;
    setState(() => _playing = true);
    v == null ? await _app.teacher.say([_d.text], always: true) : await _app.sound.voice(v);
    if (mounted && my == _turn) setState(() => _playing = false);
  }

  void _stop() {
    _turn++;
    _app.sound.stop();
    if (_playing) setState(() => _playing = false);
  }

  void _go(int to) {
    _stop();
    setState(() => _at = to);
    _play();
  }

  Future<void> _said() async {
    if (_moving) return;
    if (_playing) _stop();
    final x = _d;
    if (_done(x)) return _go(_next());
    final all = _app.store.sayAfter(x, _list);
    if (!all && !_done(x)) {
      _app.sound.fx(Fx.tap);
      return setState(() {});
    }
    _app.sound.fx(Fx.ok);
    setState(() => _moving = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      _moving = false;
      _win = all;
    });
    if (!all) _go(_next());
  }

  int _next() {
    for (var k = 1; k <= _list.length; k++) {
      final i = (_at + k) % _list.length;
      if (!_done(_list[i])) return i;
    }
    return (_at + 1) % _list.length;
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
                    title: t('تقبل الله منك يا ${s.name}', 'May Allah accept from you, ${s.name}'),
                    sub: t(
                      'قلت أذكار الصلاة اليوم: ${s.num(s.afterRounds)} من ${s.num(5)}',
                      'Adhkar after the prayer today: ${s.num(s.afterRounds)} of ${s.num(5)}',
                    ),
                    picture: 'r/rt-adhkar',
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
    final t = app.t, s = app.store, short = isShort(context), d = _d, many = d.times > 1, n = _moving ? d.times : s.afterSaid(d.id);
    final why = t(d.why, d.whyEn), title = {'kursi': 'آية الكرسي', 'q112': 'سورة الإخلاص', 'q113': 'سورة الفلق', 'q114': 'سورة الناس'}[d.id];
    return Column(
      children: [
        TopBar(
          title: t('أذكار بعد الصلاة', 'Adhkar after the prayer'),
          end: _heard
              ? RoundPic(
                  picture: _playing ? 'r/ui-pause' : 'r/ui-ear',
                  size: short ? 48 : 56,
                  label: _playing ? t('توقف', 'Pause') : t('استمع', 'Listen'),
                  onTap: _playing ? _stop : _play,
                )
              : Image.asset(img('r/rt-pray'), width: short ? 48 : 56),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              for (final (i, x) in _list.indexed)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    height: i == _at ? 14 : 10,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: _done(x) || (i == _at && _moving) ? good : (i == _at ? app.world.acc : Colors.white),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: Container(
                key: ValueKey(d.id),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                decoration: BoxDecoration(
                  color: mushaf,
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: _playing ? sun : goldLine, width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0xffb9683e), offset: Offset(0, 4)),
                    BoxShadow(color: Color(0x33301c54), blurRadius: 18, offset: Offset(0, 9)),
                  ],
                ),
                child: Column(
                  children: [
                    if (title != null) Text(t(title, d.en), style: disp(short ? 17 : 21, h: 1.3)),
                    Expanded(
                      flex: many ? 3 : 7,
                      child: FitText(
                        d.text,
                        dir: TextDirection.rtl,
                        max: 52,
                        style: (z) => d.verse ? ayah(z) : disp(z, w: FontWeight.w600, h: 1.7),
                      ),
                    ),
                    if (!s.isAr && !d.verse)
                      Expanded(
                        child: FitText(d.en, max: 17, min: 8, style: (z) => txt(z, color: mute, h: 1.3)),
                      ),
                    if (many)
                      Expanded(
                        flex: 5,
                        child: Press(
                          label: t('اضغط مع كل مرة', 'Tap each time'),
                          onTap: _said,
                          child: CustomPaint(
                            painter: _Ring(d.times, n, good),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(s.num(n), style: disp(short ? 40 : 58, h: 1.1)),
                                  Text(
                                    t('من ${s.num(d.times)}', 'of ${s.num(d.times)}'),
                                    style: disp(short ? 15 : 19, color: ink, w: FontWeight.w600, h: 1.2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (why.isNotEmpty)
                      Expanded(
                        flex: 2,
                        child: Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFD9F8EC), borderRadius: BorderRadius.circular(18)),
                          child: FitText(why, max: 19, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.4)),
                        ),
                      ),
                    SizedBox(
                      height: 20,
                      child: FitText('${t('المصدر', 'Source')}: ${t(d.source, d.sourceEn)}', lines: 1, max: 12, min: 6, style: (z) => txt(z, color: mute)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, short ? 10 : 16),
          child: Row(
            children: [
              Arrow(next: false, size: short ? 48 : 58, onTap: _at > 0 ? () => _go(_at - 1) : null),
              Expanded(
                child: !many
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Pulse(
                          on: !_playing,
                          child: BigButton(
                            text: d.verse ? t('قرأتها', 'I read it') : t('قلتها', 'I said it'),
                            picture: 'r/ui-check',
                            height: short ? 58 : 78,
                            onTap: _said,
                          ),
                        ),
                      )
                    : Center(child: Image.asset(img('r/rt-pray'), height: short ? 46 : 56)),
              ),
              Arrow(next: true, size: short ? 48 : 58, onTap: _at < _list.length - 1 ? () => _go(_at + 1) : null),
            ],
          ),
        ),
      ],
    );
  }
}

/// A ring of beads, the ones that were said filled.
class _Ring extends CustomPainter {
  const _Ring(this.n, this.on, this.color);
  final int n, on;
  final Color color;
  @override
  void paint(Canvas canvas, Size z) {
    final b = n > 9 ? .074 : .13, r = min(z.width, z.height) / 2 / (1 + b) - 1, c = z.center(Offset.zero);
    // The counter itself is the repeated action.
    final button = Rect.fromCircle(center: c, radius: r * .86);
    canvas.drawOval(button.shift(Offset(0, r * .055)), Paint()..color = const Color(0xffbc6932));
    canvas.drawOval(
      button,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xffffee99), sun]).createShader(button),
    );
    canvas.drawCircle(
      c,
      r * .84,
      Paint()
        ..color = const Color(0xfffff6bc)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = mushafEdge,
    );
    for (var i = 0; i < n; i++) {
      final a = -pi / 2 + i * 2 * pi / n, p = c + Offset(cos(a), sin(a)) * r;
      canvas.drawCircle(p, r * b, Paint()..color = i < on ? color : Colors.white);
      canvas.drawCircle(
        p,
        r * b,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = i < on ? goodInk.withValues(alpha: .4) : mushafEdge,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) => old.on != on || old.n != n;
}

/// The sunnahs of Friday: learned on any day, ticked on Friday.
class FridayScreen extends StatelessWidget {
  const FridayScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context), l = s.girl ? app.content.fridayHers : app.content.friday;
    final left = s.daysToFriday, n = l.where((x) => s.fridayDone(x.key)).length;
    final days = left == 1
        ? t('الجمعة غدا إن شاء الله', 'Friday is tomorrow, insha Allah')
        : t('بقي على الجمعة ${left == 2 ? 'يومان' : '${s.num(left)} أيام'}', 'Friday is in ${s.num(left)} days');
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(
                  title: t('يوم الجمعة', 'Friday'),
                  end: Image.asset(img('r/pr-1'), width: short ? 48 : 56),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Container(
                    width: double.infinity,
                    height: short ? 74 : 96,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0B6B5B), Color(0xFF12937A)]),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          flex: 3,
                          child: FitText(
                            s.isFriday ? t('جمعة مباركة', 'A blessed Friday') : days,
                            lines: 1,
                            max: 30,
                            min: 14,
                            style: (z) => disp(z, color: Colors.white, h: 1.2),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: s.isFriday && n > 0
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [for (var i = 0; i < l.length; i++) WinStar(on: i < n, size: short ? 22 : 28)],
                                )
                              : FitText(
                                  t('خير يوم طلعت عليه الشمس (مسلم 854)', 'The best day the sun has risen on (Muslim 854)'),
                                  lines: 1,
                                  max: 17,
                                  min: 8,
                                  style: (z) => disp(z, color: const Color(0xFFFFE9A8), w: FontWeight.w600, h: 1.3),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: GoodCards(
                    l,
                    on: (k) => s.isFriday && s.fridayDone(k),
                    onTick: (k) {
                      final on = !s.fridayDone(k);
                      s.setFriday(k, on);
                      app.sound.fx(on ? Fx.ok : Fx.tap);
                      if (on) app.teacher.praise();
                    },
                    wait: s.isFriday ? null : t('نتعلمها الآن، ونضع العلامات يوم الجمعة', 'We learn them now and tick them on Friday'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A name of Allah in gold on a night sky. No picture stands for a name.
class NameSky extends StatelessWidget {
  const NameSky(this.name, {super.key, this.radius = 16});
  final String name;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF17346B), Color(0xFF2F62B5)]),
    ),
    child: FittedBox(
      child: Text(
        name,
        textDirection: TextDirection.rtl,
        style: disp(60, color: const Color(0xFFFFDC7C), h: 1.35),
      ),
    ),
  );
}

/// Keep the day's name and the browsable index together. The full index gives more rows to the names.
class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key, this.all = false, this.first});
  final bool all;

  /// The name to open at, instead of the name of the day.
  final int? first;
  @override
  State<NamesScreen> createState() => _NamesState();
}

class _NamesState extends State<NamesScreen> {
  late final App _app = App.read(context);
  late final _names = _app.content.names;
  late final int _today = _app.store.dayNumber % _names.length;
  late int _i = widget.first ?? _today;
  late bool _all = widget.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_all) _show(_i);
    });
  }

  @override
  void dispose() {
    _app.sound.stop();
    super.dispose();
  }

  void _show(int i) {
    _app.sound.stop();
    setState(() {
      _i = i;
      _all = false;
    });
    _app.store.seeName(i);
    _say();
  }

  /// The name, then what it means where that is recorded. In English the name only: its meaning is written.
  void _say() {
    final x = _names[_i];
    _app.teacher.say([x.ar, if (_app.store.isAr) x.mean], always: true);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context);
    return PopScope(
      canPop: !_all || widget.all,
      onPopInvokedWithResult: (done, _) {
        if (!done) setState(() => _all = false);
      },
      child: Scaffold(
        body: Sky(
          place: 'sc-sky',
          child: SafeArea(
            child: Column560(
              max: 800,
              child: Column(
                children: [
                  TopBar(
                    title: t('أسماء الله الحسنى', 'The names of Allah'),
                    end: Semantics(
                      label: '${s.num(s.namesSeen)} / ${s.num(_names.length)}',
                      child: SizedBox(
                        width: short ? 48 : 56,
                        child: Column(
                          children: [
                            Image.asset(img('r/ui-star'), width: short ? 24 : 30),
                            FittedBox(child: Text(s.of(s.namesSeen, _names.length), style: white(14, h: 1.2))),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_all)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                      child: SizedBox(
                        height: short ? 104 : 144,
                        child: Press(label: t('اسم اليوم', 'Name of the day'), onTap: () => _show(_today), child: _banner(app, _today, short, listen: false)),
                      ),
                    )
                  else
                    Expanded(flex: 58, child: _card(app, short)),
                  Expanded(flex: 42, child: _grid(app, short)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _banner(App app, int id, bool short, {required bool listen}) {
    final x = _names[id], t = app.t;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xff182f68), Color(0xff365bb0)]),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Twinkles(count: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    if (id == _today) Text(t('اسم اليوم', 'Name of the day'), style: white(short ? 14 : 17, h: 1.25)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 2),
                        child: FittedBox(
                          child: Text(
                            x.ar,
                            textDirection: TextDirection.rtl,
                            style: disp(88, color: const Color(0xffffdf84), h: 1.35),
                          ),
                        ),
                      ),
                    ),
                    if (!app.store.isAr)
                      SizedBox(
                        height: short ? 19 : 26,
                        child: FitText(x.en, lines: 1, max: short ? 15 : 20, min: 9, style: (z) => white(z, h: 1.2)),
                      ),
                  ],
                ),
              ),
              if (listen && app.teacher.hears(x.ar, always: true))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: RoundPic(picture: 'r/ui-ear', size: short ? 44 : 54, label: t('استمع', 'Listen'), onTap: _say),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(App app, bool short) {
    final t = app.t, x = _names[_i];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
      child: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Panel(
                key: ValueKey(_i),
                padding: EdgeInsets.all(short ? 6 : 10),
                child: Column(
                  children: [
                    Expanded(flex: 6, child: _banner(app, _i, short, listen: true)),
                    Expanded(flex: 3, child: FitText(t(x.mean, x.meanEn), max: 26, min: 9, style: (z) => disp(z, h: 1.4))),
                    Expanded(
                      flex: 3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFD9F8EC), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            Image.asset(img('r/ui-hand'), width: short ? 34 : 46),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FitText(t(x.act, x.actEn), max: 22, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.4)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 22,
                      child: FitText('${t('المصدر', 'Source')}: ${t(x.source, x.sourceEn)}', lines: 1, max: 13, min: 7, style: (z) => txt(z, color: mute)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Arrow(next: false, size: short ? 54 : 66, onTap: () => _show((_i + _names.length - 1) % _names.length)),
              const SizedBox(width: 10),
              Expanded(
                child: BigButton(
                  text: t('كل الأسماء', 'All the names'),
                  picture: 'r/ui-star',
                  height: short ? 52 : 64,
                  onTap: () => setState(() => _all = true),
                ),
              ),
              const SizedBox(width: 10),
              Arrow(next: true, size: short ? 54 : 66, onTap: () => _show((_i + 1) % _names.length)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _grid(App app, bool short) {
    final s = app.store;
    return Column(
      children: [
        Expanded(
          child: Pages(
            key: ValueKey((_all, _i)),
            count: _names.length,
            first: _i,
            slim: true,
            gap: 6,
            tile: short ? const Size(86, 48) : const Size(104, 62),
            maxCols: 6,
            item: (_, i) {
              final x = _names[i], seen = s.nameSeen(i);
              return Press(
                label: app.t(x.ar, x.en),
                onTap: () => _show(i),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: i == _i ? sun : const Color(0xffaec5ec), borderRadius: BorderRadius.circular(17)),
                      child: NameSky(x.ar, radius: 15),
                    ),
                    if (seen) PositionedDirectional(top: 0, end: 0, child: Image.asset(img('r/ui-star'), width: short ? 14 : 18)),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(
          height: short ? 34 : 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FitText(
              app.t(
                'أسماء الله لا يحصيها عدد. وهذه 99 اسما جمعها الشيخ ابن عثيمين من القرآن والسنة.',
                'The names of Allah have no limit. These 99 were gathered by Sheikh Ibn Uthaymeen from the Quran and the Sunnah.',
              ),
              lines: 2,
              max: 14,
              min: 8,
              style: (z) => white(z, h: 1.3),
            ),
          ),
        ),
      ],
    );
  }
}
