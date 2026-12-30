import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/play.dart';
import '../core/room.dart' show prayerWord;
import '../core/sound.dart';
import '../core/theme.dart';
import 'after.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import 'games.dart';
import 'play.dart';

const dailyPrayers = [('الفجر', 'Fajr', 2), ('الظهر', 'Dhuhr', 4), ('العصر', 'Asr', 4), ('المغرب', 'Maghrib', 3), ('العشاء', 'Isha', 4)];

/// The teaching game: wudu first, then the prayer, in numbered steps. In "My room" the child only prays; the steps are all here.
class SalahScreen extends StatelessWidget {
  const SalahScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, who = app.store.girl ? 'g' : 'b', short = isShort(context);
    void open(Widget w) => Navigator.push(context, rise<void>(w));
    final rows = [
      (
        'g/drop',
        t('الوضوء خطوة بخطوة', 'Wudu, step by step'),
        t('أشاهد كل خطوة وأعمل مثلها', 'Watch each step and do the same'),
        () => open(WatchScreen(title: t('الوضوء كاملا', 'The whole wudu'), steps: wuduAll(app))),
      ),
      (
        'g/hands',
        t('أرتب خطوات الوضوء', 'Put the wudu in order'),
        t('لعبة: ماذا نغسل أولا؟', 'A game: what do we wash first?'),
        () => open(gameDoor(gameList.firstWhere((g) => g.$1 == 'wudu'), App.read(context).store)),
      ),
      (
        'r/ps-2-$who',
        t('أرتب خطوات الصلاة', 'Put the prayer in order'),
        t('لعبة: ماذا نفعل بعد ذلك؟', 'A game: what comes next?'),
        () => open(const PrayOrderScreen()),
      ),
      (
        'r/ps-5-$who',
        t('ماذا نقول في كل خطوة؟', 'What do we say in each step?'),
        t('أذكار الصلاة بالصوت', 'The adhkar, said aloud'),
        () => open(const PrayOrderScreen(words: true)),
      ),
    ];
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(title: t('أتعلم الوضوء والصلاة', 'I learn wudu and prayer')),
                if (!short)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      t('كل خطوة بالصورة والصوت، ثم ألعاب الترتيب', 'Every step in pictures and sound, then ordering games'),
                      textAlign: TextAlign.center,
                      style: white(18, w: FontWeight.w600),
                    ),
                  ),
                for (final (i, x) in rows.indexed)
                  Expanded(
                    flex: i == 0 ? 6 : 5,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: i == 0 ? 152 : 128),
                        child: Padding(padding: const EdgeInsets.fromLTRB(14, 4, 14, 4), child: _row(app, short, i + 1, x)),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
                  child: Row(
                    children: [
                      _number(app, 5),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t('أشاهد الصلاة كاملة', 'Watch the whole prayer'), style: white(short ? 18 : 22, h: 1.3))),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(10, 4, 10, short ? 8 : 16),
                  child: Row(
                    children: [
                      for (final (i, p) in dailyPrayers.indexed)
                        _door(
                          'r/pr-$i',
                          t(p.$1, p.$2),
                          short,
                          () => open(
                            WatchScreen(
                              title: t('صلاة ${p.$1}', '${p.$2} prayer'),
                              steps: prayerSteps(app, p.$3),
                              moving: prayerMoving(app, p.$3),
                              then: (
                                t('أذكار بعد الصلاة', 'Adhkar after the prayer'),
                                () => Navigator.pushReplacement(context, rise<void>(const AfterScreen())),
                              ),
                            ),
                          ),
                        ),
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

  Widget _number(App app, int n) => CircleAvatar(
    radius: 15,
    backgroundColor: const Color(0xFF1F6B86),
    child: Text(app.store.num(n), style: disp(18, color: Colors.white, h: 1.15)),
  );

  Widget _row(App app, bool short, int n, (String, String, String, VoidCallback) x) => Press(
    label: x.$2,
    onTap: x.$4,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: n == 1 ? sun : paper,
        border: Border.all(color: n == 1 ? const Color(0xfffff7bc) : goldLine, width: 2),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          _number(app, n),
          const SizedBox(width: 10),
          SizedBox(
            width: short ? 62 : 84,
            child: Image.asset(img(x.$1), fit: BoxFit.contain, height: double.infinity),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Expanded(flex: 3, child: FitText(x.$2, lines: 2, max: 23, min: 11, style: (z) => disp(z, h: 1.15))),
                Expanded(
                  flex: 2,
                  child: FitText(
                    x.$3,
                    lines: 2,
                    min: 9,
                    max: 17,
                    style: (z) => disp(z, w: FontWeight.w600, color: const Color(0xff40606b), h: 1.15),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _door(String picture, String text, bool short, VoidCallback onTap) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Press(
        label: text,
        onTap: onTap,
        child: Container(
          height: short ? 76 : 94,
          padding: const EdgeInsets.fromLTRB(3, 5, 3, 2),
          decoration: BoxDecoration(
            color: paper,
            border: Border.all(color: goldLine, width: 2),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              Expanded(child: Image.asset(img(picture))),
              SizedBox(
                height: 24,
                child: FitText(text, lines: 1, max: 16, min: 8, style: (z) => disp(z, w: FontWeight.w600, h: 1.3)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The next step of the prayer by its picture, or what is said in a step.
class PrayOrderScreen extends StatefulWidget {
  const PrayOrderScreen({super.key, this.words = false});
  final bool words;
  @override
  State<PrayOrderScreen> createState() => _PrayOrderState();
}

class _PrayOrderState extends GameState<PrayOrderScreen> {
  @override
  String get place => 'sc-mosque';
  late final _steps = app.content.prayer;
  late List<PrayStep> _options;
  int _miss = -1;

  @override
  (String, String) get title => widget.words ? ('ماذا نقول؟', 'What do we say?') : ('خطوات الصلاة', 'Prayer steps');
  @override
  int get rounds => _steps.length;

  Object _same(PrayStep s) => widget.words ? s.say : s.pose;

  @override
  void start() {
    // standing twice or sitting three times looks almost the same, so only one of them is offered
    Object kind(PrayStep s) => widget.words ? s.say : const {4: 2, 7: 6, 8: 6}[s.pose] ?? s.pose;
    final now = _steps[score], seen = {kind(now)};
    _options = r.some([
      now,
      ...r.some([
        for (final x in _steps)
          if (seen.add(kind(x))) x,
      ], tier == 0 ? 1 : 2),
    ], 3);
    _miss = -1;
  }

  void _pick(int i) {
    if (_same(_options[i]) == _same(_steps[score])) {
      if (score == rounds - 1) app.store.prayerLearned();
      return right(next: start, pause: 1500);
    }
    _miss = i;
    wrong();
  }

  @override
  Widget board(BuildContext context, App app) {
    // while the star flies, score has already moved on
    final now = _steps[wait ? score - 1 : score.clamp(0, rounds - 1)], t = app.t, short = isShort(context), girl = app.store.girl;
    return Column(
      children: [
        Expanded(
          flex: widget.words ? 4 : 3,
          child: Panel(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              children: [
                Text(
                  wait || widget.words
                      ? t(now.ar, now.en)
                      : t(score == 0 ? 'كيف نبدأ الصلاة؟' : 'ماذا نفعل بعد ذلك؟', score == 0 ? 'How do we start?' : 'What comes next?'),
                  textAlign: TextAlign.center,
                  style: disp(short ? 21 : 26, h: 1.3),
                ),
                Expanded(
                  child: wait || widget.words
                      ? Row(
                          children: [
                            Expanded(child: Image.asset(img(now.picture(girl)))),
                            if (wait)
                              Expanded(
                                child: FitText(
                                  now.say,
                                  dir: TextDirection.rtl,
                                  max: 26,
                                  min: 10,
                                  style: (z) => disp(z, w: FontWeight.w600, h: 1.5),
                                ),
                              ),
                          ],
                        )
                      : Row(
                          children: [
                            // what the child has already put in order
                            for (final x in _steps.take(score).toList().reversed.take(3).toList().reversed) Expanded(child: Image.asset(img(x.picture(girl)))),
                            Expanded(child: Floaty(child: Image.asset(img('r/ui-question')))),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              for (final (i, x) in _options.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Shake(
                      times: i == _miss ? wrongs : 0,
                      child: PicTile(
                        picture: x.picture(girl),
                        label: widget.words ? x.say : t(x.ar, x.en),
                        pad: 6,
                        on: wait && _same(x) == _same(now),
                        onTap: () => _pick(i),
                        child: widget.words
                            ? FitText(
                                x.say,
                                dir: TextDirection.rtl,
                                max: 24,
                                min: 9,
                                style: (z) => disp(z, w: FontWeight.w600, h: 1.45),
                              )
                            : null,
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

/// A step to watch: picture, title, text, how many times, and the line that the teacher says when it is recorded.
/// The words of the [prayer] are said in Arabic also when the app is in English, as many times as they are in the prayer.
typedef Watch = ({String picture, String title, String text, int times, String? line, bool prayer});

List<Watch> prayerSteps(App app, int rakahs) => [
  for (final x in app.content.prayers[rakahs]!)
    (picture: x.picture(app.store.girl), title: app.t(x.ar, x.en), text: x.say, times: x.times, line: x.say, prayer: true),
];

List<Watch> wuduAll(App app) {
  final t = app.t, girl = app.store.girl;
  return [
    (
      picture: 'g/hands',
      title: t('النية', 'Intention'),
      text: t('أنوي بقلبي وأقول بسم الله', 'I make the intention and say Bismillah'),
      times: 1,
      line: 'أنوي بقلبي وأقول بسم الله',
      prayer: false,
    ),
    for (final (i, x) in wuduSteps.indexed)
      (
        picture: girl && (i == 3 || i == 5) ? '${x.$1}-girl' : x.$1,
        title: t(x.$2, 'Step ${i + 1}'),
        text: t(x.$3, x.$4),
        times: i == 5 || i == 6 ? 1 : 3,
        line: x.$3,
        prayer: false,
      ),
    (
      picture: 'g/hands',
      title: t('بعد الوضوء', 'After wudu'),
      text: t(
        'أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمدا عبده ورسوله',
        'I bear witness that there is no god but Allah alone, and that Muhammad is His servant and messenger',
      ),
      times: 1,
      line: 'أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمدا عبده ورسوله',
      prayer: false,
    ),
  ];
}

/// The words between the steps of a prayer: the takbir, or that Allah hears.
(String, String)? Function(int) prayerMoving(App app, int rakahs) {
  final l = app.content.prayers[rakahs]!;
  // the first step is the opening takbir itself
  return (to) {
    final w = to == 0 ? null : prayerWord(l[to - 1].pose, l[to].pose);
    // when the step itself begins with these words, they are said once, with the step
    return w == null || l[to].say.startsWith(w.$1) ? null : w;
  };
}

class WatchScreen extends StatefulWidget {
  const WatchScreen({super.key, required this.title, required this.steps, this.onEnd, this.moving, this.then});

  /// Where to go after the last step: a name and a way.
  final (String, VoidCallback)? then;

  /// What is said, Arabic and English, while moving to a step; for step 0 at the beginning.
  final (String, String)? Function(int to)? moving;

  /// Called when the last step is reached; then there is a button to go on.
  final VoidCallback? onEnd;
  final String title;
  final List<Watch> steps;
  @override
  State<WatchScreen> createState() => _WatchState();
}

class _WatchState extends State<WatchScreen> {
  late final App _app = App.read(context);
  int _i = 0;
  bool _on = true;
  Timer? _next;
  (String, String)? _word;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin(0));
  }

  /// Every new step or repeat ends what was going on.
  int _turn = 0;

  @override
  void dispose() {
    _turn++;
    _next?.cancel();
    _app.sound.stop();
    super.dispose();
  }

  void _after(int ms, VoidCallback f) {
    final my = _turn;
    _next?.cancel();
    _next = Timer(Duration(milliseconds: ms), () {
      if (mounted && my == _turn) f();
    });
  }

  /// First the words that are said while moving to the step, large over the picture, then the step.
  void _begin(int to, {bool words = true, bool again = false}) {
    if (!mounted) return;
    _turn++;
    final w = words ? widget.moving?.call(to) : null;
    if (w == null) return _enter(to, again);
    setState(() => _word = w);
    _app.teacher.say([w.$1], always: true);
    _after(w.$1.length < 12 ? 1700 : 2500, () => _enter(to, again));
  }

  void _enter(int to, bool again) {
    setState(() {
      _i = to;
      _word = null;
      if (to == widget.steps.length - 1) _on = _on && _heard(widget.steps[to]);
    });
    if (to == widget.steps.length - 1) widget.onEnd?.call();
    _run(again: again);
  }

  bool _heard(Watch s) => s.line != null && _app.teacher.hears(s.line!, always: s.prayer);

  /// Says the step and waits for the end of the recording; without a recording it waits as long as reading takes.
  Future<void> _run({bool again = false}) async {
    final my = ++_turn, s = widget.steps[_i], last = _i == widget.steps.length - 1;
    _next?.cancel();
    if (!mounted || !(_on || again)) return;
    // the water runs while a step of the wudu is shown
    if (!s.prayer) {
      Timer(const Duration(milliseconds: 900), () {
        if (mounted && my == _turn) _app.sound.fx(Fx.water);
      });
    }
    if (!_heard(s)) {
      if (last || !_on) return;
      return _after((2200 + s.text.length * 85 * (s.times > 1 ? 1.5 : 1)).clamp(3600, 30000).round(), () => _begin(_i + 1));
    }
    final since = DateTime.now();
    for (var k = 0; k < (s.prayer ? s.times : 1); k++) {
      await _app.teacher.say([s.line!], always: s.prayer);
      if (!mounted || my != _turn) return;
    }
    if (last && _on) setState(() => _on = false);
    // a very short line still leaves time to look at the picture
    if (_on) _after((3200 - DateTime.now().difference(since).inMilliseconds).clamp(900, 3200), () => _begin(_i + 1));
  }

  void _go(int to) {
    _app.sound.stop();
    final forward = to > _i;
    _turn++;
    setState(() => _i = to);
    // an arrow is a wish to hear the step, also when the prayer does not go on by itself
    _begin(to, words: forward, again: true);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = widget.steps[_i], short = isShort(context), n = widget.steps.length, last = _i == n - 1;
    final finished = last && (widget.then != null || widget.onEnd != null);
    final icon = _on
        ? 'r/ui-pause'
        : last
        ? 'r/ui-repeat'
        : 'r/ui-play';
    final label = _on ? t('توقف', 'Pause') : t('شغل', 'Play');
    void toggle() {
      setState(() => _on = !_on);
      _turn++;
      _next?.cancel();
      _app.sound.stop();
      if (_on) last ? _begin(0) : _run();
    }

    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(title: widget.title),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: LinearProgressIndicator(value: (_i + 1) / n, minHeight: 8, color: sun, backgroundColor: indigo),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    child: Column(
                      children: [
                        SizedBox(
                          height: short ? 36 : 48,
                          child: FitText(s.title, lines: 1, min: 14, max: 32, style: (z) => white(z, h: 1.25)),
                        ),
                        Expanded(
                          flex: s.text.length > 100 ? 4 : 6,
                          child: Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.center,
                            children: [
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(radius: .76, colors: [Color(0xfffff6d6), Color(0xccfff8e7), Color(0x00fff8e7)]),
                                ),
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                // Two superimposed poses can look like a different prayer step.
                                layoutBuilder: (current, previous) => Center(child: current),
                                transitionBuilder: (child, motion) => ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(motion), child: child),
                                child: Image.asset(img(s.picture), key: ValueKey('$_i'), fit: BoxFit.contain),
                              ),
                              if (_word != null) Positioned(left: 0, right: 0, bottom: 4, child: _Moving(_word!, key: ValueKey(_word))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          flex: s.text.length > 100 ? 6 : 4,
                          child: Panel(
                            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                            child: Column(
                              children: [
                                Expanded(
                                  child: FitText(s.text, max: 30, min: 11, style: (z) => disp(z, w: FontWeight.w600, h: 1.5)),
                                ),
                                if (_heard(s) || s.times > 1)
                                  SizedBox(
                                    height: short ? 44 : 54,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (_heard(s)) _hearAgain(app, short),
                                          if (s.times > 1) ...[
                                            const SizedBox(width: 14),
                                            for (var i = 0; i < s.times; i++) Image.asset(img('r/ui-star'), width: 24),
                                            const SizedBox(width: 8),
                                            Text(t(s.times == 2 ? 'مرتان' : 'ثلاث مرات', '${s.times} times'), style: disp(18, w: FontWeight.w600)),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (last && widget.then != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
                    child: Pulse(
                      on: !_on,
                      child: BigButton(text: widget.then!.$1, picture: 'r/rt-adhkar', height: short ? 54 : 66, onTap: widget.then!.$2),
                    ),
                  ),
                if (last && widget.onEnd != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
                    child: BigButton(text: t('تم', 'Done'), picture: 'r/ui-check', height: short ? 54 : 66, onTap: () => Navigator.pop(context)),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(14, 4, 14, short ? 10 : 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Arrow(next: false, size: short ? 58 : 68, onTap: _i > 0 ? () => _go(_i - 1) : null),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: finished
                              ? Center(
                                  child: RoundPic(picture: icon, size: short ? 54 : 62, label: label, onTap: toggle),
                                )
                              : BigButton(text: label, picture: icon, height: short ? 64 : 76, onTap: toggle),
                        ),
                      ),
                      Arrow(next: true, size: short ? 58 : 68, onTap: last ? null : () => _go(_i + 1)),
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

  Widget _hearAgain(App app, bool short) => Press(
    label: app.t('اسمع مرة أخرى', 'Hear it again'),
    onTap: () {
      _app.sound.stop();
      _run(again: true);
    },
    child: Container(
      height: short ? 44 : 54,
      padding: const EdgeInsetsDirectional.fromSTEB(6, 4, 16, 4),
      decoration: BoxDecoration(color: const Color(0xffd6f3eb), borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: short ? 18 : 23,
            backgroundColor: Colors.white,
            child: Padding(padding: const EdgeInsets.all(5), child: Image.asset(img('r/ui-ear'))),
          ),
          const SizedBox(width: 8),
          Text(app.t('اسمع مرة أخرى', 'Hear it again'), style: disp(19, h: 1.2)),
        ],
      ),
    ),
  );
}

/// The words between two steps of the prayer, large over the picture; they go away by themselves.
class _Moving extends StatelessWidget {
  const _Moving(this.word, {super.key});
  final (String, String) word;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 2400),
    builder: (_, v, c) => Opacity(
      opacity: v < .85 ? 1 : (1 - v) / .15,
      child: Transform.scale(scale: Curves.easeOutBack.transform((v * 6).clamp(0, 1)), child: c),
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xF20B6B5E), borderRadius: BorderRadius.circular(22)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            child: Text(
              word.$1,
              textDirection: TextDirection.rtl,
              style: disp(32, color: Colors.white, h: 1.4),
            ),
          ),
          if (!App.of(context).store.isAr)
            FittedBox(
              child: Text(
                word.$2,
                style: disp(17, color: Colors.white, w: FontWeight.w600),
              ),
            ),
        ],
      ),
    ),
  );
}
