import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/facts.dart';
import '../core/lesson.dart';
import '../core/store.dart' show AppStore, arabicDigits;
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import '../widgets/quran.dart';
import 'hadith.dart';
import 'certificate.dart';
import 'recite.dart';
import 'self_check.dart';
import 'surah.dart';

/// The largest letters that show the whole text on the card. Only very long texts, that would
/// become too small to read, follow the reciter instead.
double fitAyahs(List<String> verses, bool marks, double base, BoxConstraints box) => largestAyahs(verses, marks, base, box) ?? min(base, 21);

/// Null when the text does not fit with letters of [least].
double? largestAyahs(List<String> verses, bool marks, double base, BoxConstraints box, {double least = 16}) {
  final widths = <double>[], p = TextPainter(textDirection: TextDirection.rtl);
  double wide(String x) {
    p.text = TextSpan(text: x, style: ayah(20));
    p.layout();
    return p.width / 20;
  }

  for (final (i, v) in verses.indexed) {
    widths.addAll(wordsOf(v).map((w) => wide(w) + .24));
    if (marks) widths.add(wide('﴿${arabicDigits('${i + 1}')}﴾') * .8);
  }
  p.dispose();
  final w = box.maxWidth - 28, h = box.maxHeight - 40;
  for (var s = base; s >= least; s -= 1) {
    var lines = 1, x = 0.0;
    for (final k in widths) {
      if (x > 0 && x + k * s > w) {
        lines++;
        x = 0;
      }
      x += (k + .1) * s;
    }
    if (lines * s * 2.1 <= h) return s;
  }
  return null;
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.surah});
  final Surah surah;
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  Lesson? _lesson;
  final _peek = <int>{};
  Turn? _lastTurn;

  /// The time with this surah, without the breaks.
  final _time = Stopwatch();
  AppStore? _store;

  /// The running lesson, for tests.
  Lesson get lesson => _lesson!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lesson != null) return;
    final app = App.read(context);
    _store = app.store;
    _lesson = Lesson(surah: widget.surah, store: app.store, sound: app.sound, teacher: app.teacher, reciter: app.reciter)..addListener(_changed);
    // after the first frame, because the lesson saves its place at once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _lesson!.start();
    });
  }

  void _changed() {
    if (_lesson!.turn != _lastTurn) _peek.clear();
    _lastTurn = _lesson!.turn;
    _lesson!.paused || _lesson!.phase == Phase.done ? _time.stop() : _time.start();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _lesson?.dispose();
    if (_time.elapsed.inSeconds > 0) _store?.spent(_time.elapsed.inSeconds, surah: widget.surah.id);
    super.dispose();
  }

  Future<void> _leave() async {
    final l = _lesson!;
    if (l.phase != Phase.done && !l.paused) l.togglePause();
    if (l.phase == Phase.done || await askParents(context)) {
      if (mounted) Navigator.pop(context);
    } else if (mounted && l.paused) {
      l.togglePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), l = _lesson!;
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
                  child: l.phase == Phase.done ? _Done(surah: widget.surah, onBack: _leave, onPortion: _portion) : _body(app, l),
                ),
              ),
              if (l.phase == Phase.done) const Positioned.fill(child: Confetti(count: 110)),
              if (l.phase != Phase.done && l.turn == Turn.praise) Positioned.fill(child: Confetti(key: ValueKey(l.ay), count: 60)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(App app, Lesson l) {
    final t = app.t, s = app.store, n = widget.surah.verses.length, high = MediaQuery.sizeOf(context).height;
    // three sizes of phones; everything stays on the screen
    T by<T>(T tiny, T short, T tall) => high < 620
        ? tiny
        : high < 680
        ? short
        : tall;
    final gap = by(4.0, 6.0, 9.0), small = by(54.0, 62.0, 74.0), row = by(46.0, 52.0, 62.0);
    final (pose, says) = switch ((l.paused, l.turn)) {
      (true, _) => ('wave', t('توقفنا قليلا', 'A little break')),
      (_, Turn.child) => (
        'listen',
        l.silent && l.phase == Phase.listen
            ? t(s.bg('اقرأ السورة', 'اقرئي السورة'), 'Read the surah')
            : t(s.bg('دورك الآن، كرر', 'دورك الآن، كرري'), 'Your turn, repeat'),
      ),
      (_, Turn.praise) => ('cheer', t('أحسنت يا ${s.name}', 'Well done ${s.name}')),
      _ => (
        'point',
        l.phase == Phase.listen
            ? t('نستمع للسورة كاملة أولا', 'First we listen to the whole surah')
            : l.phase == Phase.link
            ? t('نربط الآيات من البداية', 'We link from the start')
            : t(s.bg('استمع للآية جيدا', 'استمعي للآية جيدا'), 'Listen carefully'),
      ),
    };
    final done = s.memorized(widget.surah.id)
        ? n
        : l.phase == Phase.listen
        ? s.ayahOf(widget.surah.id)
        : max(l.ay, s.ayahOf(widget.surah.id));
    return Padding(
      padding: EdgeInsets.fromLTRB(10, gap, 10, gap + 2),
      child: Column(
        spacing: gap,
        children: [
          _head(app, by(44.0, 50.0, 56.0)),
          SizedBox(
            height: by(44.0, 52.0, 66.0),
            child: Press(
              label: says,
              onTap: () => l.turn == Turn.child ? app.teacher.yourTurn() : null,
              child: Row(
                children: [
                  AspectRatio(aspectRatio: 1, child: Image.asset(img('r/tch-$pose'))),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: by(3, 4, 6)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          Expanded(
                            child: FitText(
                              says,
                              lines: 2,
                              max: by(16, 18, 21),
                              min: 10,
                              style: (z) => disp(z, w: FontWeight.w600, h: 1.2),
                            ),
                          ),
                          if (l.phase == Phase.repeat || l.turn == Turn.praise) ...[const SizedBox(width: 6), _rounds(app, l, by(19, 22, 25))],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AyahNumbers(count: n, at: l.at, done: done, size: by(34, 38, 44), onTap: l.goTo),
          Expanded(child: _card(app, l, n)),
          SizedBox(
            height: by(68.0, 78.0, 104.0),
            child: Center(child: _main(app, l, by(52, 60, 80))),
          ),
          Row(
            spacing: by(4, 5, 7),
            children: [
              for (final x in [
                ActionTile(
                  picture: l.paused ? 'r/ui-play' : 'r/ui-pause',
                  text: l.paused ? t('نكمل', 'Go on') : t('توقف', 'Pause'),
                  height: small,
                  onTap: l.togglePause,
                ),
                ActionTile(picture: 'r/ui-back', flip: !s.isAr, text: t('الآية التالية', 'Next ayah'), height: small, onTap: l.hasNext ? l.next : null),
                ActionTile(picture: 'r/ui-repeat', text: t('من الأول', 'Start over'), height: small, onTap: l.restart),
                ActionTile(
                  picture: l.hides ? 'r/ui-scroll' : 'r/ui-hide',
                  text: l.hides ? t('أظهر الآية', 'Show ayah') : t('أخف الآية', 'Hide ayah'),
                  height: small,
                  onTap: () {
                    _peek.clear();
                    l.toggleHide();
                  },
                ),
                ActionTile(picture: 'r/ui-scroll', text: t('السورة كاملة', 'Whole surah'), height: small, onTap: () => _whole(l)),
                ActionTile(picture: 'r/ui-headphones', text: t('القارئ', 'Reciter'), height: small, onTap: () => _reciter(app, l)),
              ])
                Expanded(child: x),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ActionTile(
                  picture: 'r/ui-mic',
                  text: t('اسمع تلاوتي', 'Listen to me'),
                  wide: true,
                  height: row,
                  color: const Color(0xFFFFE6EE),
                  onTap: () => _recite(l),
                ),
              ),
              Expanded(
                child: ActionTile(
                  picture: 'r/ui-hand',
                  text: t('أسمع لنفسي بالأزرار', 'Check myself'),
                  wide: true,
                  height: row,
                  color: const Color(0xFFFFF1CC),
                  onTap: () => _self(l),
                ),
              ),
            ],
          ),
          PortionButton(height: row, onTap: _portion),
        ],
      ),
    );
  }

  Widget _head(App app, double h) {
    final t = app.t, s = app.store, q = widget.surah;
    return SizedBox(
      height: h,
      child: Row(
        children: [
          RoundPic(picture: 'r/ui-back', flip: s.isAr, size: h, label: t('رجوع', 'Back'), onTap: _leave),
          const SizedBox(width: 8),
          Expanded(
            child: Press(
              label: '${t('سورة ${q.ar}', 'Surah ${q.en}')}، ${surahLine(s, q)}',
              onTap: _info,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(t('سورة ${q.ar}', 'Surah ${q.en}'), style: disp(24, h: 1.2)),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(surahLine(s, q), style: txt(15, w: FontWeight.w600, h: 1.2)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 104,
            child: ActionTile(picture: 'r/ui-bulb', text: t('عن السورة', 'About'), wide: true, height: h, onTap: _info),
          ),
        ],
      ),
    );
  }

  static const _tints = [Color(0xFFFFE7A8), Color(0xFFCDEBFF), Color(0xFFFFD6E5), Color(0xFFD8F5DC), Color(0xFFE7DBFF), Color(0xFFFFE0C7)];

  Widget _card(App app, Lesson l, int n) {
    // on the child's turn in linking they recite everything from the first ayah
    final whole = l.turn == Turn.child && (l.phase == Phase.link || l.phase == Phase.listen);
    final from = whole ? 0 : l.cur, to = whole ? (l.phase == Phase.listen ? n - 1 : l.ay) : l.cur;
    final letters = [for (var i = from; i <= to; i++) bare(widget.surah.verses[i]).length].fold(0, (a, b) => a + b);
    final fit = (MediaQuery.sizeOf(context).width / 390).clamp(.8, 1.35);
    final base =
        fit *
        (letters < 16
            ? 56
            : letters < 30
            ? 46
            : letters < 60
            ? 37
            : letters < 110
            ? 31
            : 26);
    final color = _tints[l.cur % _tints.length];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 340),
      transitionBuilder: (c, a) => ScaleTransition(
        scale: Tween(begin: .9, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
        child: FadeTransition(opacity: a, child: c),
      ),
      child: Container(
        key: ValueKey('$from-$to'),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Color.lerp(color, Colors.white, .35),
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Center(
          child: LayoutBuilder(
            builder: (_, box) {
              final size = fitAyahs([for (var i = from; i <= to; i++) widget.surah.verses[i]], whole, base, box);
              return _Follow(
                progress: l.turn == Turn.reciter ? app.sound.progress : null,
                child: ValueListenableBuilder<double>(
                  valueListenable: app.sound.progress,
                  builder: (_, v, _) => Wrap(
                    textDirection: TextDirection.rtl,
                    alignment: WrapAlignment.center,
                    spacing: size * .1,
                    children: [for (var i = from; i <= to; i++) ..._ayahWords(app, l, i, size, v, whole)],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Words light up with the reciter (by their length), and some hide on the child's turn.
  List<Widget> _ayahWords(App app, Lesson l, int i, double size, double v, bool whole) {
    final ws = wordsOf(widget.surah.verses[i]), len = [for (final w in ws) bare(w).length + 1], total = len.fold(0, (a, b) => a + b);
    final follow = l.turn == Turn.reciter && !l.silent && !l.paused, at = ((v - .04) / .9).clamp(0.0, 1.0) * total;
    var sum = 0;
    return [
      for (final (k, w) in ws.indexed)
        () {
          final now = follow && v > .02 && at > sum && at <= sum + len[k], past = follow && at > sum + len[k];
          sum += len[k];
          final id = i * 1000 + k, hid = (ws.length > 1 || l.hideLevel > 3) && Lesson.hidden(l.hideLevel, k) && !_peek.contains(id);
          return GestureDetector(
            onTap: hid ? () => setState(() => _peek.add(id)) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: EdgeInsets.symmetric(horizontal: size * .12),
              decoration: BoxDecoration(
                color: now
                    ? app.world.acc
                    : hid
                    ? Colors.white.withValues(alpha: .75)
                    : app.world.acc.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                w,
                textDirection: TextDirection.rtl,
                style: ayah(
                  size,
                  color: hid
                      ? ink.withValues(alpha: 0)
                      : past
                      ? const Color(0xFF0B7A5E)
                      : ink,
                ),
              ),
            ),
          );
        }(),
      if (whole)
        Text(
          '﴿${arabicDigits('${i + 1}')}﴾',
          textDirection: TextDirection.rtl,
          style: ayah(size * .8, color: gold),
        ),
    ];
  }

  Widget _rounds(App app, Lesson l, double size) => Semantics(
    label: '${app.store.num(l.rep)} / ${app.store.num(Lesson.rounds)}',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < Lesson.rounds; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: AnimatedScale(
              scale: i < l.rep ? 1.08 : .86,
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              child: ColorFiltered(
                colorFilter: i < l.rep ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.mode(Color(0xFFD5DEE6), BlendMode.srcIn),
                child: Image.asset(img('r/ui-star'), width: size, height: size),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _main(App app, Lesson l, double h) {
    final t = app.t;
    if (l.paused) {
      return SizedBox(
        width: 280,
        child: BigButton(text: t('نكمل', 'Go on'), picture: 'r/ui-play', height: h, onTap: l.togglePause),
      );
    }
    if (l.turn == Turn.child) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Floaty(
            amount: 0,
            tilt: 0,
            scale: .035,
            period: const Duration(milliseconds: 1500),
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BigButton(text: t('قلتها', 'I said it'), picture: 'r/ui-check', height: h, color: const Color(0xFF2E9E2A), onTap: l.saidIt),
                  const SizedBox(height: 5),
                  if (!l.silent)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: ValueListenableBuilder<double>(
                        valueListenable: l.childTime,
                        builder: (_, v, _) =>
                            LinearProgressIndicator(value: 1 - v, minHeight: 9, backgroundColor: Colors.white, color: const Color(0xFF8FD98B)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return SizedBox(
      height: h,
      child: const FittedBox(child: _Waves()),
    );
  }

  /// The lesson waits while the child looks at something else, and goes on by itself afterwards.
  /// [sound]: the other page used the loudspeaker, so the ayah is read again from its start.
  Future<T?> _aside<T>(Future<T?> Function() go, {bool sound = true}) async {
    final l = _lesson!, was = l.paused;
    if (!was) l.togglePause();
    if (sound) l.cut = true;
    final r = await go();
    if (mounted && !was && l.paused) l.togglePause();
    return r;
  }

  void _info() => _aside(() => showSurah(context, widget.surah));

  void _whole(Lesson l) =>
      _aside(() => Navigator.push(context, rise<void>(WholeSurahScreen(surah: widget.surah, now: l.phase == Phase.listen ? null : l.ay))), sound: false);

  void _reciter(App app, Lesson l) => _aside(() async {
    if (await pickReciter(context)) l.reciter = app.reciter;
  });

  /// What the child is learning now: the whole surah, what was linked so far or one ayah.
  (int, int) _part(Lesson l) => switch (l.phase) {
    Phase.listen || Phase.done => (0, widget.surah.verses.length - 1),
    Phase.link => (0, l.ay),
    Phase.repeat => (l.ay, l.ay),
  };
  int? _here(Lesson l) => l.phase == Phase.listen ? null : l.ay;

  void _recite(Lesson l) {
    final (from, to) = _part(l);
    _aside(() => Navigator.push(context, rise<void>(ReciteScreen(surah: widget.surah, from: from, to: to + 1, ay: _here(l)))));
  }

  void _self(Lesson l) {
    final (from, to) = _part(l);
    _aside(() => Navigator.push(context, rise<void>(SelfScreen(surah: widget.surah, from: from, to: to, ay: _here(l)))));
  }

  /// The portion of the day is finished: no code is asked, and the hadith of the day comes next.
  Future<void> _portion() async {
    final app = App.read(context), l = _lesson!, s = app.store, was = l.paused || l.phase == Phase.done;
    if (!was) l.togglePause();
    if (!s.portionDone && await showCard<bool>(context, _sure) != true) {
      if (mounted && !was && l.paused) l.togglePause();
      return;
    }
    if (!mounted) return;
    s.finishPortion();
    l.end();
    await Navigator.pushAndRemoveUntil(context, rise<void>(const HadithScreen(afterPortion: true)), (r) => r.isFirst);
  }

  Widget _sure(BuildContext c) {
    final app = App.read(context), t = app.t, s = app.store;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t('هل حفظت ورد اليوم؟', 'Did you memorize today\'s portion?'), textAlign: TextAlign.center, style: disp(25)),
        const SizedBox(height: 6),
        Text(
          t('سمعت في الدرس ${s.num(s.ayahsToday)} من ${s.num(s.goal)}.', 'In the lesson: ${s.ayahsToday} of ${s.goal}.'),
          textAlign: TextAlign.center,
          style: txt(18),
        ),
        const SizedBox(height: 14),
        BigButton(text: t('نعم، أنجزته', 'Yes, I did'), picture: 'r/ui-check', height: 64, onTap: () => Navigator.pop(c, true)),
        const SizedBox(height: 8),
        BigButton(text: t('أكمل الحفظ', 'Keep memorizing'), height: 56, color: const Color(0xFFE6EEF5), textColor: ink, onTap: () => Navigator.pop(c, false)),
      ],
    );
  }
}

/// While the reciter reads: moving bars around the headphones, nothing to press.
class _Waves extends StatefulWidget {
  const _Waves();
  @override
  State<_Waves> createState() => _WavesState();
}

class _WavesState extends State<_Waves> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = App.of(context).world.pri;
    Widget bars(int from) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 4; i++)
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              final v = ((_c.value * 2 + (i + from) * .27) % 2 - 1).abs();
              return Container(
                width: 9,
                height: 16 + 40 * v,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: .45 + .5 * v),
                  borderRadius: BorderRadius.circular(9),
                ),
              );
            },
          ),
      ],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [bars(0), const SizedBox(width: 12), Image.asset(img('r/ui-headphones'), width: 84, height: 84), const SizedBox(width: 12), bars(4)],
    );
  }
}

class _Done extends StatefulWidget {
  const _Done({required this.surah, required this.onBack, required this.onPortion});
  final Surah surah;
  final VoidCallback onBack, onPortion;
  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) App.read(context).teacher.say(['ما شاء الله', 'حفظت السورة']);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RoundPic(picture: 'r/ui-back', flip: s.isAr, label: t('رجوع', 'Back'), onTap: widget.onBack),
          ),
          Text(t('ما شاء الله يا ${s.name}', 'Masha Allah ${s.name}'), textAlign: TextAlign.center, style: disp(34)),
          Text(
            t('حفظت سورة ${widget.surah.ar}', 'You memorized Surah ${widget.surah.en}'),
            textAlign: TextAlign.center,
            style: disp(24, color: app.world.pri),
          ),
          const SizedBox(height: 8),
          Stars(s.stars(widget.surah.id), size: 66, pop: true),
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) {
                final h = min(c.maxHeight * .88, c.maxWidth * .92);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Hero3(look: s.look, height: h, onTap: () => app.teacher.praise()),
                    Floaty(
                      child: Image.asset(img('n/badge-trophy'), width: h * .4, height: h * .4),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: BigButton(
              text: t(s.bg('اختبر نفسك', 'اختبري نفسك'), 'Test yourself'),
              sub: s.stars(widget.surah.id) < 3 ? t(s.bg('اربح النجمة الثالثة', 'اربحي النجمة الثالثة'), 'Win the third star') : null,
              picture: 'r/ui-star',
              onTap: () => Navigator.push(context, rise<void>(SelfScreen(surah: widget.surah, from: 0, to: widget.surah.verses.length - 1))),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ActionTile(
                  picture: 'r/ui-mic',
                  text: t('اسمع تلاوتي', 'Listen to me'),
                  wide: true,
                  height: isShort(context) ? 50 : 62,
                  color: const Color(0xFFFFE6EE),
                  onTap: () => Navigator.push(context, rise<void>(ReciteScreen(surah: widget.surah))),
                ),
              ),
              Expanded(
                child: ActionTile(
                  picture: 'n/badge-medal',
                  text: t('شهادتي', 'My certificate'),
                  wide: true,
                  height: isShort(context) ? 50 : 62,
                  color: const Color(0xFFFFF1CC),
                  onTap: paperOf(context, widget.surah),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PortionButton(height: isShort(context) ? 50 : 62, onTap: widget.onPortion),
        ],
      ),
    );
  }
}

/// Scrolls a long ayah along with the reciter.
class _Follow extends StatefulWidget {
  const _Follow({required this.progress, required this.child});
  final ValueListenable<double>? progress;
  final Widget child;
  @override
  State<_Follow> createState() => _FollowState();
}

class _FollowState extends State<_Follow> {
  final _c = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.progress?.addListener(_move);
  }

  @override
  void didUpdateWidget(_Follow old) {
    super.didUpdateWidget(old);
    old.progress?.removeListener(_move);
    widget.progress?.addListener(_move);
  }

  @override
  void dispose() {
    widget.progress?.removeListener(_move);
    _c.dispose();
    super.dispose();
  }

  void _move() {
    if (!_c.hasClients || _c.position.maxScrollExtent <= 0) return;
    final to = _c.position.maxScrollExtent * ((widget.progress!.value - .15) / .7).clamp(0.0, 1.0);
    if ((to - _c.offset).abs() > 2) _c.animateTo(to, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(controller: _c, padding: const EdgeInsets.fromLTRB(14, 14, 14, 14), child: widget.child);
}
