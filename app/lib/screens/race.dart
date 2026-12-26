import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/race.dart';
import '../core/sound.dart';
import '../core/store.dart' show arabicDigits;
import '../core/theme.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';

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
                            if (!r.over) RoundPic(picture: 'r/ui-ear', label: t('اسمع الآية', 'Hear the ayah'), onTap: _hint),
                          ],
                        ),
                      ),
                      _road(r),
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
                            child: SingleChildScrollView(
                              reverse: true,
                              padding: const EdgeInsets.all(16),
                              child: Text.rich(
                                TextSpan(
                                  children: [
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
                                ),
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.center,
                                style: ayah(r.at > 14 ? 28 : 36),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (r.over) _end(app, r) else _choices(app, r),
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

  Widget _road(Race r) => Padding(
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
                  right: (w - car) * (.02 + .9 * r.progress),
                  bottom: h * .08,
                  child: Floaty(
                    amount: 1.5,
                    tilt: .01,
                    period: const Duration(milliseconds: 700),
                    child: Image.asset(img('r/lr-car'), width: car),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );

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

  Widget _end(App app, Race r) {
    final t = app.t;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Stars(r.medal, size: 62, pop: true),
          const SizedBox(height: 4),
          Text(
            r.won
                ? t('وصلت إلى خط النهاية', 'You reached the finish line')
                : t(app.store.bg('وصلت، جرب بأخطاء أقل', 'وصلت، جربي بأخطاء أقل'), 'You made it, try with fewer mistakes'),
            textAlign: TextAlign.center,
            style: disp(24),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: BigButton(text: t('الخريطة', 'Map'), picture: 'n/ic-quran', height: 72, onTap: _leave),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BigButton(
                  text: t('مرة أخرى', 'Again'),
                  picture: 'r/ui-repeat',
                  height: 72,
                  color: app.world.acc,
                  textColor: ink,
                  onTap: () => setState(() => _race = _new()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
