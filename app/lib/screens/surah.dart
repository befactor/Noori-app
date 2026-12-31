import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/facts.dart';
import '../core/sound.dart';
import '../core/store.dart' show arabicDigits;
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/quran.dart';
import 'lesson.dart' show largestAyahs;
import 'meanings.dart';

/// About a surah: where it was revealed, how long it is, what it is about, and why it was revealed.
/// True when the child then went on to the meanings of its words.
Future<bool> showSurah(BuildContext context, Surah q, {bool words = true}) async {
  final app = App.read(context);
  final go = await showCard<bool>(context, (c) => _About(q, words: words));
  if (app.teacher.hears(aboutLine(q))) await app.sound.stop();
  if (go != true || !context.mounted) return false;
  await Navigator.push(context, rise<void>(MeaningScreen(surah: q, inLesson: true)));
  return true;
}

class _About extends StatelessWidget {
  const _About(this.q, {required this.words});
  final Surah q;
  final bool words;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, why = reasons[q.id], about = t(q.sumAr ?? '', q.sumEn ?? '');
    final short = isShort(context);
    Widget fact(String big, String small) => Expanded(
      child: Container(
        height: short ? 62 : 80,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1CA),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: goldLine),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: FitText(big, lines: 1, max: 26, style: (z) => disp(z, color: const Color(0xFF00665D), h: 1.2)),
            ),
            Expanded(
              flex: 4,
              child: FitText(small, lines: 2, max: 15, min: 8, style: (z) => txt(z, color: ink, h: 1.2)),
            ),
          ],
        ),
      ),
    );
    TextSpan head(String x) => TextSpan(
      text: '$x\n',
      style: TextStyle(color: app.world.pri, fontWeight: FontWeight.w600),
    );
    final heads = [t('عن ماذا تتحدث؟', 'What is it about?'), t('لماذا نزلت؟', 'Why was it revealed?')];
    final line = aboutLine(q), say = app.teacher.hears(line);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: short ? 60 : 116,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            image: DecorationImage(
              image: AssetImage(img('r/tf-${q.id}')),
              fit: BoxFit.cover,
              colorFilter: const ColorFilter.mode(Color(0x770C2147), BlendMode.srcOver),
            ),
          ),
          child: Row(
            spacing: 4,
            children: [
              Image.asset(img('r/ui-bulb'), width: short ? 32 : 44),
              Expanded(
                child: FitText(t('سورة ${q.ar}', 'Surah ${q.en}'), lines: 2, max: short ? 22 : 29, style: (z) => white(z, h: 1.15)),
              ),
              if (say) RoundPic(picture: 'r/ui-ear', size: 48, label: t('استمع', 'Listen'), onTap: () => app.teacher.say([line])),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 6,
          children: [
            fact(revealed(s, q), t('مكان النزول', 'Revealed')),
            fact(s.num(q.verses.length), t('عدد الآيات', 'Ayahs')),
            fact(s.num(q.id), t('رقمها في المصحف', 'Number in the mushaf')),
          ],
        ),
        const SizedBox(height: 10),
        Flexible(
          child: FitText(
            '$about ${why == null ? '' : t(why.ar, why.en)}',
            hug: true,
            max: short ? 18 : 21,
            min: 10,
            style: (z) => txt(z, h: 1.5),
            spans: [
              if (about.isNotEmpty) ...[head(heads[0]), TextSpan(text: about)],
              if (why != null) ...[
                if (about.isNotEmpty) const TextSpan(text: '\n'),
                head(heads[1]),
                TextSpan(text: '${t(why.ar, why.en)}\n'),
                TextSpan(
                  text: t('المصدر: ${why.source}', 'Source: ${why.sourceEn}'),
                  style: const TextStyle(color: mute),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        BigButton(text: t('فهمت', 'I got it'), picture: 'r/ui-check', height: 54, onTap: () => Navigator.pop(context, false)),
        if (words) ...[
          const SizedBox(height: 8),
          ActionTile(
            picture: 'r/ui-question',
            text: t('معاني الكلمات', 'Word meanings'),
            wide: true,
            height: 48,
            color: app.world.bg1,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ],
    );
  }
}

/// The child or a parent chooses who recites. A touch on the ear lets them hear a voice first. True when it changed.
Future<bool> pickReciter(BuildContext context) async {
  final app = App.read(context), was = app.reciter.key;
  await showCard<void>(context, (c) {
    final app = App.of(c), t = app.t;
    Future<void> hear(Reciter r) async {
      try {
        await app.sound.reciteAyah(r, 112, 1);
      } on AudioUnavailable {
        // no internet: the voice can still be chosen
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t(app.store.bg('اختر القارئ', 'اختاري القارئ'), 'Choose the reciter'), style: disp(24)),
        const SizedBox(height: 8),
        for (final r in app.content.reciters)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                RoundPic(picture: 'r/ui-ear', size: 52, label: t('اسمع ${r.ar}', 'Hear ${r.en}'), onTap: () => hear(r)),
                const SizedBox(width: 8),
                Expanded(
                  child: Press(
                    label: t(r.ar, r.en),
                    onTap: () {
                      app.store.reciter = r.key;
                      Navigator.pop(c);
                    },
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: r.key == app.reciter.key ? const Color(0xFFD9F6EA) : app.world.bg1,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: r.key == app.reciter.key ? good : app.world.bg1, width: 3),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: FitText(t(r.ar, r.en), lines: 1, max: 20, min: 10, style: (z) => disp(z, h: 1.25))),
                          if (r.key == app.reciter.key) Image.asset(img('r/ui-check'), width: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        BigButton(text: t('إغلاق', 'Close'), height: 50, color: const Color(0xFFE6EEF5), textColor: ink, onTap: () => Navigator.pop(c)),
      ],
    );
  });
  await app.sound.stop();
  return app.reciter.key != was;
}

/// The whole surah to look at, with the ayah of the lesson marked. A long one is turned like the pages of a book.
class WholeSurahScreen extends StatefulWidget {
  const WholeSurahScreen({super.key, required this.surah, this.now});
  final Surah surah;
  final int? now;
  @override
  State<WholeSurahScreen> createState() => _WholeSurahScreenState();
}

class _WholeSurahScreenState extends State<WholeSurahScreen> {
  PageController? _c;
  Size? _size;
  List<(int, int, double)> _pages = const [];
  int _at = 0;

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  /// (first ayah, the one after the last, size of the letters) of each page.
  static List<(int, int, double)> _cut(List<String> v, BoxConstraints box) {
    double? size(int a, int b, [double least = 19]) => largestAyahs(v.sublist(a, b), true, 34, box, least: least, verseOffset: a);
    final out = <(int, int, double)>[];
    for (var a = 0; a < v.length;) {
      var b = size(a, v.length) == null ? a + 1 : v.length;
      while (b < v.length && size(a, b + 1) != null) {
        b++;
      }
      out.add((a, b, size(a, b, 12) ?? 12));
      a = b;
    }
    return out;
  }

  void _measure(BoxConstraints box) {
    if (_size == box.biggest) return;
    _size = box.biggest;
    _pages = _cut(widget.surah.verses, box);
    final now = widget.now ?? 0;
    _at = _pages.indexWhere((p) => now >= p.$1 && now < p.$2);
    _c?.dispose();
    _c = PageController(initialPage: _at);
  }

  void _turn(int d) => _c!.animateToPage(_at + d, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context), q = widget.surah, foot = short ? 72.0 : 92.0;
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                TopBar(title: t('سورة ${q.ar}', 'Surah ${q.en}')),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, all) {
                      // the card has a margin of 12 and an edge of 5 on each side
                      _measure(BoxConstraints.tight(Size(all.maxWidth - 34, all.maxHeight - foot - 14)));
                      final more = _pages.length > 1;
                      return Column(
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFFFF1C9), mushaf, mushaf, Color(0xFFFFF1C9)],
                                  stops: [0, .16, .84, 1],
                                ),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(color: const Color(0xFF076E70), width: 5),
                                boxShadow: const [
                                  BoxShadow(color: goldLine, spreadRadius: 2),
                                  BoxShadow(color: Color(0x55301C54), blurRadius: 10, offset: Offset(0, 7)),
                                ],
                              ),
                              foregroundDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(color: goldLine, width: 1.5, strokeAlign: -8),
                              ),
                              child: PageView(
                                controller: _c,
                                onPageChanged: (p) => setState(() => _at = p),
                                children: [for (final p in _pages) _page(p.$1, p.$2, p.$3)],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: foot,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                spacing: 10,
                                children: [
                                  if (more) Arrow(next: false, size: short ? 48 : 60, onTap: _at > 0 ? () => _turn(-1) : null),
                                  Expanded(
                                    child: BigButton(
                                      text: t('إلى الدرس', 'To the lesson'),
                                      picture: more ? null : 'r/ui-play',
                                      height: short ? 54 : 66,
                                      onTap: () => Navigator.pop(context),
                                    ),
                                  ),
                                  if (more) Arrow(next: true, size: short ? 48 : 60, onTap: _at < _pages.length - 1 ? () => _turn(1) : null),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(int from, int to, double size) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Wrap(
        textDirection: TextDirection.rtl,
        alignment: WrapAlignment.center,
        spacing: size * .1,
        children: [
          for (var i = from; i < to; i++) ...[
            for (final w in wordsOf(widget.surah.verses[i]))
              Container(
                padding: EdgeInsets.symmetric(horizontal: size * .12),
                decoration: i == widget.now ? BoxDecoration(color: const Color(0xFFFFE4A0), borderRadius: BorderRadius.circular(7)) : null,
                child: Text(w, textDirection: TextDirection.rtl, style: ayah(size)),
              ),
            Text(
              '﴿${arabicDigits('${i + 1}')}﴾',
              textDirection: TextDirection.rtl,
              style: ayah(size * .8, color: gold),
            ),
          ],
        ],
      ),
    ),
  );
}
