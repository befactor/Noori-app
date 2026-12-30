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
import 'certificate.dart' show paperOf;
import 'lesson.dart' show fitAyahs;

/// The child recites a hidden ayah, looks at it, and says whether it was right. It needs no microphone and no internet.
class SelfScreen extends StatefulWidget {
  const SelfScreen({super.key, required this.surah, required this.from, required this.to, this.ay});
  final Surah surah;

  /// The first and the last ayah, from 0, both included.
  final int from, to;

  /// The ayah of the lesson, for choosing the part.
  final int? ay;
  @override
  State<SelfScreen> createState() => _SelfScreenState();
}

class _SelfScreenState extends State<SelfScreen> {
  late final App _app = App.read(context);
  late int _from = widget.from, _to = widget.to;
  late List<int> _ask;
  int _at = 0, _seen = 0, _again = 0;
  bool _open = false;
  int get _count => _to - _from + 1;
  bool get _over => _at >= _ask.length;
  List<String> get _words => wordsOf(widget.surah.verses[_ask[_at]]);

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _ask = [for (var i = _from; i <= _to; i++) i];
    _at = _seen = _again = 0;
    _open = false;
  }

  void _part(int from, int to) {
    _app.sound.stop();
    setState(() {
      _from = from;
      _to = to;
      _reset();
    });
  }

  void _help() => setState(() {
    _seen++;
    if (_seen >= _words.length) _open = true;
  });

  Future<void> _show() async {
    _app.sound.fx(Fx.ok);
    setState(() => _open = true);
    try {
      await _app.sound.reciteAyah(_app.reciter, widget.surah.id, _ask[_at] + 1);
    } on AudioUnavailable {
      // no internet and not saved: the child reads it
    }
  }

  void _judge(bool right) {
    _app.sound.stop();
    if (right) _app.sound.fx(Fx.ok);
    setState(() {
      if (!right) {
        _again++;
        _ask.add(_ask[_at]); // asked again at the end
      }
      _at++;
      _seen = 0;
      _open = false;
    });
    if (!_over) return;
    final id = widget.surah.id;
    if (_count == widget.surah.verses.length && _app.store.memorized(id)) {
      // passed, as in the web app: at most two ayahs had to be repeated
      _again <= 2 ? _app.store.thirdStar(id) : _app.store.review(id);
    }
    _app.sound.fx(Fx.clap);
    _app.teacher.praise();
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, short = isShort(context);
    return QuietExit(
      child: Scaffold(
        body: Sky(
          child: Stack(
            children: [
              SafeArea(
                child: Column560(
                  child: Column(
                    children: [
                      TopBar(title: t('سورة ${widget.surah.ar}', 'Surah ${widget.surah.en}')),
                      PartChips(surah: widget.surah, ay: widget.ay ?? PartChips.here(app, widget.surah), from: _from, to: _to, onPick: _part),
                      if (_over) ..._end(app, short) else ..._question(app, short),
                    ],
                  ),
                ),
              ),
              if (_over) const Positioned.fill(child: Confetti(count: 90)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _question(App app, bool short) {
    final t = app.t, s = app.store, i = _ask[_at], n = s.num(i + 1);
    Widget big(String pic, String text, Color color, VoidCallback f) => Expanded(
      child: Press(
        label: text,
        onTap: f,
        child: Container(
          height: short ? 92 : 124,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 12, offset: const Offset(0, 5))],
          ),
          child: Column(
            children: [
              Expanded(flex: 5, child: Image.asset(img(pic))),
              Expanded(flex: 4, child: FitText(text, lines: 2, max: 22, min: 11, style: (z) => disp(z, h: 1.2))),
            ],
          ),
        ),
      ),
    );
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TeacherSays(
          size: short ? 58 : 88,
          pose: 'listen',
          text: _open ? t('هل قلتها مثلها؟', 'Did you say it like this?') : t(s.bg('قل الآية $n من حفظك', 'قولي الآية $n من حفظك'), 'Say ayah $n from memory'),
          onTap: () {},
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: LinearProgressIndicator(value: _at / _ask.length, minHeight: 12, backgroundColor: Colors.white, color: app.world.acc),
        ),
      ),
      Expanded(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: mushaf,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _open ? good : Colors.white, width: 5),
            boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: LayoutBuilder(
            builder: (_, box) {
              final fit = (MediaQuery.sizeOf(context).width / 390).clamp(.8, 1.35), size = fitAyahs([widget.surah.verses[i]], true, 46 * fit, box);
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                  child: Wrap(
                    textDirection: TextDirection.rtl,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: size * .16,
                    children: [
                      for (final (k, w) in _words.indexed)
                        () {
                          final see = _open || k < _seen;
                          return Semantics(
                            label: see ? null : t('كلمة مخفية', 'A hidden word'),
                            excludeSemantics: !see,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: EdgeInsets.symmetric(vertical: see ? 0 : size * .3),
                              padding: EdgeInsets.symmetric(horizontal: size * .12),
                              height: see ? null : size * 1.5,
                              decoration: BoxDecoration(color: see ? mushaf : const Color(0xFFEFE4C4), borderRadius: BorderRadius.circular(12)),
                              child: Text(
                                w,
                                textDirection: TextDirection.rtl,
                                style: ayah(size, color: see ? ink : ink.withValues(alpha: 0)),
                              ),
                            ),
                          );
                        }(),
                      Text(
                        '﴿${arabicDigits('${i + 1}')}﴾',
                        textDirection: TextDirection.rtl,
                        style: ayah(size * .8, color: gold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, short ? 12 : 20),
        child: Row(
          spacing: 10,
          children: _open
              ? [
                  big('r/ui-check', t('قلتها صحيحة', 'I was right'), const Color(0xFFD9F6EA), () => _judge(true)),
                  big('r/ui-repeat', t('أعيدها', 'Once more'), const Color(0xFFFFEFC2), () => _judge(false)),
                ]
              : [
                  big('r/ui-check', t('قلتها، أرني الآية', 'I said it, show me'), const Color(0xFFD9F6EA), _show),
                  big('r/ui-bulb', t('ساعدني بكلمة', 'Give me a word'), const Color(0xFFFFEFC2), _help),
                ],
        ),
      ),
    ];
  }

  List<Widget> _end(App app, bool short) {
    final t = app.t, s = app.store, n = _count;
    // the whole of a memorized surah: the stars are those of the surah, and its certificate is here
    final whole = n == widget.surah.verses.length && s.memorized(widget.surah.id), paper = whole ? paperOf(context, widget.surah) : null;
    final what = n == 1
        ? 'الآية'
        : n == 2
        ? 'آيتين'
        : ayahCount(s, n);
    final stars = whole
        ? s.stars(widget.surah.id)
        : _again == 0
        ? 3
        : _again <= n / 2
        ? 2
        : 1;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(
          height: short ? 84 : 110,
          child: FitText(
            t(
              'أحسنت يا ${s.name}، سمعت $what${_again > 0 ? '، وأعدت ما نسيته.' : ' من حفظك من أول مرة.'}',
              'Well done ${s.name}, you recited ${n == 1 ? 'the ayah' : '$n ayahs'}${_again > 0 ? ' and repeated what you forgot.' : ' the first time.'}',
            ),
            max: 27,
            style: (z) => white(z, h: 1.4),
          ),
        ),
      ),
      Stars(stars, size: short ? 58 : 76, pop: true),
      Expanded(
        child: LayoutBuilder(
          builder: (_, c) => Align(
            alignment: Alignment.bottomCenter,
            child: Hero3(look: s.look, height: (c.maxHeight * .92).clamp(60, 420), onTap: app.teacher.praise),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, short ? 12 : 20),
        child: Column(
          spacing: 8,
          children: [
            BigButton(text: t('إلى الدرس', 'To the lesson'), picture: 'r/ui-play', height: short ? 60 : 76, onTap: () => Navigator.pop(context)),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: ActionTile(
                    picture: 'r/ui-repeat',
                    text: t(s.bg('أعد التسميع', 'أعيدي التسميع'), 'Again'),
                    wide: true,
                    height: short ? 52 : 62,
                    onTap: () => setState(_reset),
                  ),
                ),
                if (paper != null)
                  Expanded(
                    child: ActionTile(
                      picture: 'n/badge-medal',
                      text: t('شهادتي', 'My certificate'),
                      wide: true,
                      height: short ? 52 : 62,
                      color: const Color(0xFFFFF1CC),
                      onTap: paper,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ];
  }
}
