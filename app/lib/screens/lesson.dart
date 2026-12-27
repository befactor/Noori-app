import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/lesson.dart';
import '../core/store.dart' show arabicDigits;
import '../core/theme.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'race.dart';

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

  /// The running lesson, for tests.
  Lesson get lesson => _lesson!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lesson != null) return;
    final app = App.read(context);
    _lesson = Lesson(surah: widget.surah, store: app.store, sound: app.sound, teacher: app.teacher, reciter: app.reciter)..addListener(_changed);
    // after the first frame, because the lesson saves its place at once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _lesson!.start();
    });
  }

  void _changed() {
    if (_lesson!.turn != _lastTurn) _peek.clear();
    _lastTurn = _lesson!.turn;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _lesson?.dispose();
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
                  child: l.phase == Phase.done ? _Done(surah: widget.surah, onBack: _leave) : _body(app, l),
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
    final t = app.t, s = app.store, n = widget.surah.verses.length, short = isShort(context);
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
            ? t('نستمع للسورة أولا', 'First we listen')
            : l.phase == Phase.link
            ? t('نربط الآيات من البداية', 'We link from the start')
            : t(s.bg('استمع جيدا', 'استمعي جيدا'), 'Listen carefully'),
      ),
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(
            children: [
              RoundPic(picture: 'r/ui-back', flip: s.isAr, label: t('رجوع', 'Back'), onTap: _leave),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('سورة ${widget.surah.ar}', 'Surah ${widget.surah.en}'), style: disp(22, h: 1.2)),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: l.done),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 14, backgroundColor: Colors.white, color: app.world.acc),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Image.asset(img('n/badge-trophy'), width: 46, height: 46),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TeacherSays(size: short ? 62 : 96, pose: pose, text: says, onTap: () => l.turn == Turn.child ? app.teacher.yourTurn() : null),
        ),
        Expanded(
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 6), child: _card(app, l, n)),
        ),
        if (l.phase == Phase.repeat || l.turn == Turn.praise) _rounds(app, l) else const SizedBox(height: 8),
        SizedBox(
          height: short ? 88 : 116,
          child: Center(child: _main(app, l)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RoundPic(picture: 'r/ui-repeat', label: t('من الأول', 'Start over'), showLabel: !short, onTap: l.restart),
              RoundPic(
                picture: l.paused ? 'r/ui-play' : 'r/ui-pause',
                label: l.paused ? t('نكمل', 'Go on') : t('توقف', 'Pause'),
                showLabel: !short,
                onTap: l.togglePause,
              ),
              RoundPic(picture: 'r/ui-ear', label: t('أعد الآية', 'Hear again'), showLabel: !short, onTap: l.previous),
              RoundPic(picture: 'r/ui-bulb', label: t('المعنى', 'Meaning'), showLabel: !short, onTap: () => _meaning(app, l)),
            ],
          ),
        ),
      ],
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
        margin: const EdgeInsets.only(top: 18),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Color.lerp(color, Colors.white, .35),
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Center(
              child: LayoutBuilder(
                builder: (_, box) {
                  final size = _fitSize([for (var i = from; i <= to; i++) widget.surah.verses[i]], whole, base, box);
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
            Positioned(
              top: -26,
              child: Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gold,
                  border: Border.all(color: Colors.white, width: 4),
                ),
                child: Text(app.store.num(l.cur + 1), style: disp(22, color: Colors.white, h: 1.2)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The largest letters that show the whole text on the card. Only very long texts, that would
  /// become too small to read, follow the reciter instead.
  static double _fitSize(List<String> verses, bool marks, double base, BoxConstraints box) {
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
    for (var s = base; s >= 16; s -= 1) {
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
    return base < 21 ? base : 21;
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
          final id = i * 1000 + k, hid = ws.length > 1 && Lesson.hidden(l.hideLevel, k) && !_peek.contains(id);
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

  Widget _rounds(App app, Lesson l) => Semantics(
    label: '${app.store.num(l.rep)} / ${app.store.num(Lesson.rounds)}',
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < Lesson.rounds; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedScale(
              scale: i < l.rep ? 1.08 : .86,
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              child: ColorFiltered(
                colorFilter: i < l.rep ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.mode(Color(0xCCFFFFFF), BlendMode.srcIn),
                child: Image.asset(img('r/ui-star'), width: 42, height: 42),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _main(App app, Lesson l) {
    final t = app.t;
    if (l.paused) {
      return SizedBox(
        width: 280,
        child: BigButton(text: t('نكمل', 'Go on'), picture: 'r/ui-play', onTap: l.togglePause),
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
                  BigButton(
                    text: t('قلتها', 'I said it'),
                    picture: 'r/ui-check',
                    height: isShort(context) ? 64 : 84,
                    color: const Color(0xFF2E9E2A),
                    onTap: l.saidIt,
                  ),
                  const SizedBox(height: 7),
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
    return const _Waves();
  }

  void _meaning(App app, Lesson l) {
    if (!l.paused) l.togglePause();
    final s = widget.surah, words = s.words.where((w) => w.$1 == l.cur + 1).toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Panel(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(img('r/tf-${s.id}'), height: MediaQuery.sizeOf(c).height * .24, errorBuilder: (_, _, _) => const SizedBox()),
                  ),
                  const SizedBox(height: 10),
                  Text(app.t(s.sumAr ?? '', s.sumEn ?? ''), textAlign: TextAlign.center, style: txt(18, h: 1.7)),
                  for (final w in words)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${w.$2}: ',
                              style: disp(20, color: app.world.pri),
                            ),
                            TextSpan(text: w.$3, style: txt(18)),
                          ],
                        ),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 14),
                  BigButton(text: app.t('فهمت', 'Got it'), picture: 'r/ui-check', height: 66, onTap: () => Navigator.pop(c)),
                ],
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      if (mounted && l.paused) l.togglePause();
    });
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
  const _Done({required this.surah, required this.onBack});
  final Surah surah;
  final VoidCallback onBack;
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
              text: t('سباق الآيات', 'Verse race'),
              sub: t(s.bg('اربح النجمة الثالثة', 'اربحي النجمة الثالثة'), 'Win the third star'),
              picture: 'r/ui-flag',
              onTap: () => Navigator.pushReplacement(context, rise<void>(RaceScreen(surah: widget.surah))),
            ),
          ),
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
  Widget build(BuildContext context) => SingleChildScrollView(controller: _c, padding: const EdgeInsets.fromLTRB(14, 26, 14, 14), child: widget.child);
}
