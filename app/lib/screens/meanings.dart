import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/facts.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/quran.dart';
import 'lesson.dart';
import 'surah.dart';

/// All surahs with their pictures: a touch opens what the surah is about.
class MeaningsScreen extends StatelessWidget {
  const MeaningsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t;
    final list = [
      for (final s in app.content.surahs)
        if (s.sumAr != null) s,
    ];
    return Scaffold(
      body: Sky(
        place: 'sc-farm',
        child: SafeArea(
          child: Column560(
            max: 760,
            child: Column(
              children: [
                TopBar(title: t('معاني السور', 'Meanings of the surahs')),
                Expanded(
                  child: Pages(
                    count: list.length,
                    maxCols: 3,
                    tile: isShort(context) ? const Size(92, 110) : const Size(108, 130),
                    item: (_, i) => Cover(
                      picture: 'r/tf-${list[i].id}',
                      title: t(list[i].ar, list[i].en),
                      done: app.store.meaningRead(list[i].id),
                      onTap: () => Navigator.push(context, rise<void>(MeaningScreen(surah: list[i]))),
                    ),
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

/// What a surah is about, then its hard words in small pages. A touch on a word opens its meaning.
class MeaningScreen extends StatefulWidget {
  const MeaningScreen({super.key, required this.surah, this.inLesson = false});

  /// Opened from the lesson of this surah: the last button goes back to it.
  final bool inLesson;
  final Surah surah;
  @override
  State<MeaningScreen> createState() => _MeaningScreenState();
}

class _MeaningScreenState extends State<MeaningScreen> {
  late final App _app = App.read(context);
  final _c = PageController();
  final _open = <int>{};
  int _at = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _app.store.readMeaning(widget.surah.id);
      _about();
    });
  }

  void _about() {
    final x = widget.surah.sumAr;
    if (x == null) return;
    // the longer line with the name of the surah, once it is recorded
    final line = aboutLine(widget.surah);
    _app.teacher.say([_app.teacher.hears(line) ? line : x]);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go(int d) => _c.animateToPage(_at + d, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = widget.surah, short = isShort(context), words = s.words, per = short ? 3 : 4;
    final pages = 1 + (words.length / per).ceil(), last = _at == pages - 1;
    return QuietExit(
      child: Scaffold(
        body: Sky(
          place: 'sc-farm',
          child: SafeArea(
            child: Column560(
              child: Column(
                children: [
                  TopBar(
                    title: t('سورة ${s.ar}', 'Surah ${s.en}'),
                    end: RoundPic(
                      picture: 'r/ui-bulb',
                      size: short ? 48 : 56,
                      label: t('عن السورة', 'About'),
                      onTap: () => showSurah(context, s, words: false),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _c,
                      onPageChanged: (p) {
                        app.sound.fx(Fx.tap);
                        setState(() => _at = p);
                        if (p > 0) app.sound.stop();
                      },
                      children: [_first(app, s), for (var p = 0; p < pages - 1; p++) _words(app, s, p * per, per)],
                    ),
                  ),
                  Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Dots(pages, _at)),
                  Padding(
                    padding: EdgeInsets.fromLTRB(14, 2, 14, short ? 8 : 16),
                    child: Row(
                      spacing: 10,
                      children: [
                        if (_at > 0) Arrow(next: false, size: short ? 50 : 60, onTap: () => _go(-1)),
                        Expanded(
                          child: last
                              ? BigButton(
                                  text: t('هيا نحفظ السورة', 'Let\'s memorize it'),
                                  picture: 'n/ic-quran',
                                  height: short ? 56 : 74,
                                  onTap: () =>
                                      widget.inLesson ? Navigator.pop(context) : Navigator.pushReplacement(context, rise<void>(LessonScreen(surah: s))),
                                )
                              : BigButton(text: _at == 0 ? t('معاني الكلمات', 'The words') : t('التالي', 'Next'), height: short ? 56 : 74, onTap: () => _go(1)),
                        ),
                      ],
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

  Widget _first(App app, Surah s) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
    child: Column(
      children: [
        Expanded(
          flex: 5,
          child: Center(child: Floaty(amount: 3, tilt: 0, child: Framed('r/tf-${s.id}', ratio: 1.12))),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 4,
          child: Press(
            label: app.t(s.sumAr ?? '', s.sumEn ?? ''),
            onTap: _about,
            child: Panel(
              child: Column(
                children: [
                  SizedBox(
                    height: isShort(context) ? 28 : 38,
                    child: FitText(app.t('عن ماذا تتحدث السورة؟', 'What is it about?'), lines: 1, max: 25, style: (z) => disp(z, color: app.world.pri, h: 1.3)),
                  ),
                  Expanded(
                    child: FitText(app.t(s.sumAr ?? '', s.sumEn ?? ''), max: 27, min: 12, style: (z) => disp(z, w: FontWeight.w600, h: 1.45)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _words(App app, Surah s, int from, int per) {
    final short = isShort(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
      child: Column(
        children: [
          SizedBox(
            height: short ? 30 : 42,
            child: FitText(
              app.t(app.store.bg('اضغط الكلمة لتعرف معناها', 'اضغطي الكلمة لتعرفي معناها'), 'Touch a word to see its meaning'),
              lines: 1,
              max: 24,
              style: (z) => white(z, h: 1.3),
            ),
          ),
          for (var i = from; i < from + per; i++)
            Expanded(
              child: i >= s.words.length
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Press(
                        key: ValueKey('word$i'),
                        label: '${s.words[i].$2}${_open.contains(i) ? ': ${s.words[i].$3}' : ''}',
                        fx: Fx.pop,
                        onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: _open.contains(i) ? const Color(0xFFFFF6DA) : Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: _open.contains(i) ? app.world.acc : Colors.white, width: 4),
                            boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: FitText(
                                  s.words[i].$2,
                                  lines: 1,
                                  max: 34,
                                  min: 14,
                                  dir: TextDirection.rtl,
                                  style: (z) => disp(z, color: app.world.pri, h: 1.3),
                                ),
                              ),
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 380),
                                  reverseDuration: const Duration(milliseconds: 90),
                                  switchInCurve: Curves.elasticOut,
                                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                                  child: _open.contains(i)
                                      ? FitText(
                                          s.words[i].$3,
                                          key: const ValueKey('open'),
                                          lines: 2,
                                          max: 25,
                                          min: 12,
                                          dir: TextDirection.rtl,
                                          style: (z) => disp(z, w: FontWeight.w600, h: 1.25),
                                        )
                                      : Image.asset(img('r/ui-question'), key: const ValueKey('closed')),
                                ),
                              ),
                            ],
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
