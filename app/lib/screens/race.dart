import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/race.dart';
import '../core/sound.dart';
import '../core/store.dart' show arabicDigits;
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'certificate.dart';

/// The race that suits the child: by reading, or by listening.
Widget raceOf(App app, Surah surah) => app.store.listens ? ListenRaceScreen(surah: surah) : RaceScreen(surah: surah);

void _change(BuildContext context, Surah surah, {required bool listen}) {
  final app = App.read(context);
  app.sound.stop();
  app.store.listens = listen;
  Navigator.pushReplacement(context, rise<void>(raceOf(app, surah)));
}

/// The third star of a surah: pick the next word and the car moves to the gate.
class RaceScreen extends StatefulWidget {
  const RaceScreen({super.key, required this.surah, this.race});
  final Surah surah;
  final Race? race;
  @override
  State<RaceScreen> createState() => _RaceScreenState();
}

class _RaceScreenState extends State<RaceScreen> {
  Race? _race;
  String? _bad;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _race ??= widget.race ?? _new();
  }

  Race _new() {
    final app = App.read(context);
    return Race(widget.surah, app.content.surahs, age: app.store.age);
  }

  void _pick(String w) {
    final app = App.read(context), r = _race!, before = r.at;
    final ok = r.pick(w);
    app.sound.fx(ok ? Fx.ok : Fx.no);
    setState(() => _bad = ok ? null : w);
    if (!ok) {
      if (r.mistakes % 2 == 1) app.teacher.tryAgain();
      return;
    }
    if (r.over && before != r.at) {
      if (r.won) app.store.raceWon(widget.surah.id);
      app.sound.fx(Fx.clap);
      app.teacher.praise();
    }
  }

  Future<void> _hint() async {
    final app = App.read(context);
    try {
      await app.sound.reciteAyah(app.reciter, widget.surah.id, _race!.ayahNow + 1);
    } on AudioUnavailable {
      // no internet and not saved: the race goes on without the hint
    }
  }

  Future<void> _leave() async {
    if (_race!.over || await askParents(context)) {
      if (!mounted) return;
      App.read(context).sound.stop();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, r = _race!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _leave();
      },
      child: Scaffold(
        body: Sky(
          child: Stack(
            children: [
              SafeArea(
                child: Column560(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: Row(
                          children: [
                            RoundPic(picture: 'r/ui-back', flip: s.isAr, label: t('رجوع', 'Back'), onTap: _leave),
                            const SizedBox(width: 10),
                            Expanded(child: Text(t('سباق ${widget.surah.ar}', 'Race: ${widget.surah.en}'), style: disp(24))),
                            if (!r.over && r.at == 0 && s.age < 8) ...[
                              RoundPic(
                                picture: 'r/ui-headphones',
                                label: t('سباق الاستماع', 'Listening race'),
                                onTap: () => _change(context, widget.surah, listen: true),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (!r.over) RoundPic(picture: 'r/ui-ear', label: t('اسمع الآية', 'Hear the ayah'), onTap: _hint),
                          ],
                        ),
                      ),
                      RaceRoad(r.progress),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: mushaf,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: mushafEdge, width: 4),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: FitText(
                              '',
                              spans: [
                                for (final (i, w) in r.words.indexed)
                                  if (i < r.at) ...[
                                    TextSpan(
                                      text: '${w.$1} ',
                                      style: TextStyle(color: i == r.at - 1 ? const Color(0xFF0B7A5E) : ink),
                                    ),
                                    if (i + 1 == r.words.length || r.words[i + 1].$2 != w.$2)
                                      TextSpan(
                                        text: '﴿${arabicDigits('${w.$2 + 1}')}﴾ ',
                                        style: const TextStyle(color: gold),
                                      ),
                                  ],
                                if (!r.over)
                                  const TextSpan(
                                    text: '؟',
                                    style: TextStyle(color: gold),
                                  ),
                              ],
                              dir: TextDirection.rtl,
                              reverse: true,
                              max: 38,
                              min: 17,
                              style: ayah,
                            ),
                          ),
                        ),
                      ),
                      if (r.over)
                        RaceEnd(
                          won: r.won,
                          medal: r.medal,
                          onMap: _leave,
                          onAgain: () => setState(() => _race = _new()),
                          onPaper: paperOf(context, widget.surah),
                        )
                      else
                        _choices(app, r),
                    ],
                  ),
                ),
              ),
              if (r.over) const Positioned.fill(child: Confetti(count: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choices(App app, Race r) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 14, 12, 22),
    child: Column(
      children: [
        Text(app.t('ما الكلمة التالية؟', 'Which word comes next?'), style: disp(22)),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final o in r.options)
              Press(
                key: ValueKey('${r.at}-$o'),
                label: o,
                onTap: () => _pick(o),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: isShort(context) ? const BoxConstraints(minWidth: 86, minHeight: 66) : const BoxConstraints(minWidth: 108, minHeight: 84),
                  padding: EdgeInsets.symmetric(horizontal: isShort(context) ? 8 : 18),
                  decoration: BoxDecoration(
                    color: _bad == o ? const Color(0xFFFFD9D2) : Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: _bad == o ? const Color(0xFFF3A99B) : app.world.acc, width: 4),
                    boxShadow: [BoxShadow(color: ink.withValues(alpha: .14), blurRadius: 10, offset: const Offset(0, 6))],
                  ),
                  child: Text(o, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: ayah(isShort(context) ? 27 : 32)),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

/// The road with the car on it; the gate is the end.
class RaceRoad extends StatelessWidget {
  const RaceRoad(this.progress, {super.key, this.head});
  final double progress;

  /// The child who sits in the car.
  final String? head;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: AspectRatio(
        aspectRatio: isShort(context) ? 3 : 2.5,
        child: LayoutBuilder(
          builder: (_, c) {
            final w = c.maxWidth, h = c.maxHeight, car = w * .27;
            return Stack(
              children: [
                Positioned.fill(child: Image.asset(img('r/lr-road'), fit: BoxFit.cover)),
                Positioned(
                  left: w * .02,
                  bottom: h * .06,
                  child: Image.asset(img('r/lr-gate'), height: h * .86),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack,
                  right: (w - car) * (.02 + .9 * progress),
                  bottom: h * .08,
                  child: Floaty(
                    amount: 1.5,
                    tilt: .01,
                    period: const Duration(milliseconds: 700),
                    child: SizedBox(
                      width: car,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (head != null) Positioned(left: car * .3, bottom: car * .3, width: car * .42, child: Image.asset(img(head!))),
                          Image.asset(img('r/lr-car'), width: car),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// Stars, and what to do after the race.
class RaceEnd extends StatelessWidget {
  const RaceEnd({super.key, required this.won, required this.medal, required this.onMap, required this.onAgain, this.onPaper});
  final bool won;
  final int medal;
  final VoidCallback onMap, onAgain;

  /// Opens the certificate of a surah that was memorized.
  final VoidCallback? onPaper;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Stars(medal, size: 62, pop: true),
          const SizedBox(height: 4),
          Text(
            won
                ? t('وصلت إلى خط النهاية', 'You reached the finish line')
                : t(app.store.bg('وصلت، جرب بأخطاء أقل', 'وصلت، جربي بأخطاء أقل'), 'You made it, try with fewer mistakes'),
            textAlign: TextAlign.center,
            style: disp(24),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: BigButton(text: t('الخريطة', 'Map'), picture: 'n/ic-quran', height: 72, onTap: onMap),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BigButton(text: t('مرة أخرى', 'Again'), picture: 'r/ui-repeat', height: 72, color: app.world.acc, textColor: ink, onTap: onAgain),
              ),
            ],
          ),
          if (onPaper != null) ...[
            const SizedBox(height: 10),
            BigButton(text: t('شهادتي', 'My certificate'), picture: 'r/ui-medal', height: 60, color: const Color(0xFFB3862A), onTap: onPaper),
          ],
        ],
      ),
    );
  }
}

enum _Part { hear, repeat, ask, pick, noNet, go }

/// The third star for a child who does not read yet: repeat the ayah, then choose the lantern that said it.
class ListenRaceScreen extends StatefulWidget {
  const ListenRaceScreen({super.key, required this.surah, this.race});
  final Surah surah;
  final ListenRace? race;
  @override
  State<ListenRaceScreen> createState() => ListenRaceState();
}

class ListenRaceState extends State<ListenRaceScreen> with SingleTickerProviderStateMixin {
  late final App app = App.read(context);
  late ListenRace race;
  late final _hold = AnimationController(vsync: this)
    ..addListener(() => setState(() {}))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && _part == _Part.repeat) _next();
    });
  _Part _part = _Part.hear;
  int _lit = -1, _bad = -1, _turn = 0;

  @override
  void initState() {
    super.initState();
    race = widget.race ?? _new();
    WidgetsBinding.instance.addPostFrameCallback((_) => _step());
  }

  ListenRace _new() => ListenRace(widget.surah, age: app.store.age, known: app.store.memorized(widget.surah.id) ? 999 : app.store.ayahOf(widget.surah.id));

  @override
  void dispose() {
    _turn++;
    app.sound.stop();
    _hold.dispose();
    super.dispose();
  }

  /// Plays an ayah. Null when something else began meanwhile.
  Future<Duration?> _play(int my, int ayah) async {
    try {
      final d = await app.sound.reciteAyah(app.reciter, widget.surah.id, ayah + 1);
      return mounted && my == _turn ? d : null;
    } on AudioUnavailable {
      if (mounted && my == _turn) setState(() => _part = _Part.noNet);
      return null;
    }
  }

  Future<void> _step() async {
    if (!mounted || race.over) return;
    final my = ++_turn, a = race.step.ayah;
    setState(() {
      _part = race.step.find ? _Part.ask : _Part.hear;
      _lit = _bad = -1;
      _hold.value = 0;
    });
    final d = await _play(my, a);
    if (d == null) return;
    if (!race.step.find) {
      _hold.duration = Duration(milliseconds: (d.inMilliseconds * .65).round().clamp(1200, 9000));
      setState(() => _part = _Part.repeat);
      return app.teacher.yourTurn();
    }
    for (var i = 0; i < race.options.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted || my != _turn) return;
      setState(() => _lit = i);
      if (await _play(my, race.options[i]) == null) return;
    }
    setState(() {
      _lit = -1;
      _part = _Part.pick;
    });
  }

  void _next({bool counted = false}) {
    final my = ++_turn;
    app.sound.fx(Fx.ok);
    setState(() {
      _part = _Part.go;
      if (!counted) race.next();
      _hold.value = 0;
    });
    if (race.over) {
      if (race.won) app.store.raceWon(widget.surah.id);
      app.sound.fx(Fx.clap);
      app.teacher.praise();
      return;
    }
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted && my == _turn) _step();
    });
  }

  void _choose(int i) {
    if (race.pick(i)) return _next(counted: true);
    final my = ++_turn;
    app.sound.fx(Fx.no);
    setState(() => _bad = i);
    app.teacher.tryAgain();
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted && my == _turn) _step();
    });
  }

  Future<void> _leave() async {
    if (race.over || await askParents(context)) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _leave();
      },
      child: Scaffold(
        body: Sky(
          child: Stack(
            children: [
              SafeArea(
                child: Column560(
                  child: Column(
                    children: [
                      TopBar(
                        title: t('سباق ${widget.surah.ar}', 'Race: ${widget.surah.en}'),
                        onBack: _leave,
                        end: race.at == 0
                            ? RoundPic(
                                picture: 'n/ic-quran',
                                size: isShort(context) ? 48 : 56,
                                label: t('سباق القراءة', 'Reading race'),
                                onTap: () => _change(context, widget.surah, listen: false),
                              )
                            : null,
                      ),
                      RaceRoad((race.at + (_part == _Part.repeat ? _hold.value : 0)) / race.steps.length, head: 'r/ch-${s.look}-h'),
                      if (race.over)
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (_, c) => Hero3(look: s.look, height: min(c.maxHeight * .92, 420), onTap: app.teacher.praise),
                                ),
                              ),
                              RaceEnd(
                                won: race.won,
                                medal: race.medal,
                                onPaper: paperOf(context, widget.surah),
                                onMap: _leave,
                                onAgain: () {
                                  setState(() => race = _new());
                                  _step();
                                },
                              ),
                            ],
                          ),
                        )
                      else
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                            child: Panel(radius: 34, child: _body(app)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (race.over) const Positioned.fill(child: Confetti(count: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(String ar, String en) => SizedBox(
    height: isShort(context) ? 34 : 44,
    child: FitText(app.t(ar, en), lines: 1, max: 26, min: 11, style: (z) => disp(z, h: 1.3)),
  );

  Widget _body(App app) {
    if (_part == _Part.noNet) {
      return Column(
        children: [
          Expanded(child: Image.asset(img('r/ui-headphones'))),
          _line('لم يصل صوت القارئ، تأكد من الإنترنت', 'The recitation did not load, check the internet'),
          BigButton(text: app.t('أعد المحاولة', 'Try again'), picture: 'r/ui-repeat', height: 66, onTap: _step),
        ],
      );
    }
    final s = app.store, girl = s.girl;
    if (!race.step.find || (_part == _Part.go && race.step.find && race.at.isOdd)) {
      final mine = _part == _Part.repeat;
      return Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) {
                final k = min(c.maxWidth, c.maxHeight) * .94;
                return Center(
                  child: Listener(
                    onPointerDown: mine ? (_) => _hold.forward() : null,
                    onPointerUp: (_) => _hold.stop(),
                    onPointerCancel: (_) => _hold.stop(),
                    child: Semantics(
                      button: true,
                      label: mine ? app.t('اضغط مطولا وكرر الآية', 'Hold and repeat the ayah') : app.t('استمع إلى الآية', 'Listen to the ayah'),
                      child: SizedBox.square(
                        dimension: k,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Pulse(
                              on: !_hold.isAnimating,
                              child: Container(
                                width: k * .86,
                                height: k * .86,
                                padding: EdgeInsets.all(k * .1),
                                decoration: BoxDecoration(shape: BoxShape.circle, color: mine ? const Color(0xFFFFF0C4) : const Color(0xFFD8EEFF)),
                                child: Image.asset(img(mine ? 'r/tch-listen' : 'r/ui-ear')),
                              ),
                            ),
                            SizedBox.square(
                              dimension: k * .92,
                              child: CircularProgressIndicator(
                                value: mine ? _hold.value : 0,
                                strokeWidth: k * .06,
                                strokeCap: StrokeCap.round,
                                color: good,
                                backgroundColor: mine ? const Color(0xFFFFDF8A) : const Color(0x00000000),
                              ),
                            ),
                            if (mine && !_hold.isAnimating)
                              Positioned(
                                right: k * .08,
                                bottom: k * .04,
                                width: k * .32,
                                child: IgnorePointer(child: Floaty(amount: 10, child: Image.asset(img('r/ui-hand')))),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          mine
              ? _line(girl ? 'اضغطي مطولا وكرري الآية' : 'اضغط مطولا وكرر الآية', 'Hold and repeat the ayah')
              : _line(girl ? 'استمعي إلى الآية' : 'استمع إلى الآية', 'Listen to the ayah'),
        ],
      );
    }
    final pick = _part == _Part.pick;
    return Column(
      children: [
        RoundPic(picture: 'r/ui-ear', size: isShort(context) ? 60 : 84, label: app.t('اسمع الآية مرة أخرى', 'Hear the ayah again'), onTap: _step),
        const SizedBox(height: 6),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < race.options.length; i++)
                Expanded(
                  child: Shake(
                    times: i == _bad ? race.mistakes : 0,
                    child: Press(
                      key: ValueKey('lamp$i'),
                      label: app.t('الفانوس ${s.num(i + 1)}', 'Lantern ${i + 1}'),
                      onTap: pick ? () => _choose(i) : null,
                      child: AnimatedScale(
                        scale: _lit == i ? 1.45 : 1.22,
                        duration: const Duration(milliseconds: 260),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 260),
                          opacity: pick || _lit == i || _part == _Part.go ? 1 : .5,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [if (_lit == i) const BoxShadow(color: Color(0x99FFD65A), blurRadius: 40, spreadRadius: 4)],
                            ),
                            child: Pulse(on: pick, child: Image.asset(img('r/lr-lamp-${const ['red', 'blue', 'green'][i]}'))),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        pick
            ? _line('أي فانوس قال الآية؟', 'Which lantern said the ayah?')
            : _line(girl ? 'استمعي إلى الفوانيس' : 'استمع إلى الفوانيس', 'Listen to the lanterns'),
      ],
    );
  }
}
