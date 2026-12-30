import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/recite.dart';
import '../core/sound.dart';
import '../core/store.dart' show arabicDigits;
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import '../widgets/quran.dart';
import 'lesson.dart' show fitAyahs;
import 'self_check.dart';

const _right = Color(0xFF0B7A5E), _wrong = Color(0xFFC62828);

/// The first time, a parent reads what the microphone does and agrees. Only then does the phone ask its own question.
Future<bool> micAllowed(BuildContext context) async {
  final app = App.read(context), t = app.t;
  if (app.store.mic) return true;
  if (!await askParents(context) || !context.mounted) return false;
  final yes = await showDialog<bool>(
    context: context,
    barrierColor: ink.withValues(alpha: .55),
    builder: (c) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(18),
      child: Column560(
        max: 420,
        child: Panel(
          edge: app.world.acc,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.asset(img('r/ui-mic'), width: 50, height: 50),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t('للوالدين: الميكروفون', 'For parents: the microphone'), style: disp(21))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  t(
                    'يسمع الهاتف تلاوة الطفل، ويحولها إلى كلمات ليقارنها ربيع بالآيات. يعمل الميكروفون عند الضغط على الزر فقط، ولا نحفظ التسجيل ولا يصل إلينا.\n\n'
                        'إن لم يستطع الهاتف فهم الصوت وحده، ترسله خدمة الكلام فيه إلى Apple أو Google لتحويله إلى كلمات.\n\n'
                        'الدرس يعمل كاملا من دون الميكروفون.',
                    'The phone listens to the child and turns the recitation into words, and Rabee compares them with the ayahs. The microphone works only after the button is pressed. We keep no recording and none reaches us.\n\n'
                        'If the phone cannot do this alone, its speech service sends the sound to Apple or Google to turn it into words.\n\n'
                        'The whole lesson works without the microphone.',
                  ),
                  style: txt(16),
                ),
                const SizedBox(height: 14),
                BigButton(text: t('أوافق', 'I agree'), picture: 'r/ui-check', height: 60, onTap: () => Navigator.pop(c, true)),
                const SizedBox(height: 8),
                BigButton(text: t('ليس الآن', 'Not now'), height: 52, color: const Color(0xFFE6EEF5), textColor: ink, onTap: () => Navigator.pop(c, false)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (yes == true) app.store.mic = true;
  return yes == true;
}

/// The child recites, words turn green as the phone hears them, and those to repeat turn red.
class ReciteScreen extends StatefulWidget {
  const ReciteScreen({super.key, required this.surah, this.from = 0, this.to, this.ay});
  final Surah surah;
  final int from;
  final int? to;

  /// The ayah of the lesson, for choosing the part.
  final int? ay;
  @override
  State<ReciteScreen> createState() => _ReciteScreenState();
}

class _ReciteScreenState extends State<ReciteScreen> {
  late int _from = widget.from, _to = widget.to ?? widget.surah.verses.length;
  late List<String> verses = widget.surah.verses.sublist(_from, _to);
  late Recital _r = Recital(verses)..addListener(_changed);
  late final App _app;
  final _here = GlobalKey();
  bool _hide = false;
  Hearing? _was;

  @override
  void initState() {
    super.initState();
    _app = App.read(context);
  }

  void _changed() {
    if (!mounted) return;
    if (_r.state != _was && _r.state == Hearing.done) {
      if (_r.right) _app.sound.fx(Fx.clap);
      // the phone gives the loudspeaker back a moment later
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _r.state == Hearing.done) _r.right ? _app.teacher.praise() : _app.teacher.tryAgain();
      });
    }
    _was = _r.state;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _here.currentContext;
      if (c != null && c.mounted && _r.state == Hearing.listening) Scrollable.ensureVisible(c, alignment: .4, duration: const Duration(milliseconds: 300));
    });
  }

  @override
  void dispose() {
    _r.dispose();
    super.dispose();
  }

  void _part(int from, int to) {
    _app.sound.stop();
    _r.dispose();
    setState(() {
      _from = from;
      _to = to + 1;
      verses = widget.surah.verses.sublist(_from, _to);
      _r = Recital(verses)..addListener(_changed);
      _was = null;
    });
  }

  void _self() {
    _app.sound.stop();
    Navigator.pushReplacement(context, rise<void>(SelfScreen(surah: widget.surah, from: _from, to: _to - 1, ay: widget.ay)));
  }

  Future<void> _press() async {
    final r = _r;
    if (r.state == Hearing.listening) return r.stop();
    if (r.state == Hearing.checking || !await micAllowed(context) || !mounted) return;
    await _app.sound.stop();
    if (mounted && r == _r) await r.start();
  }

  Future<void> _listen(int ayah) async {
    if (_r.state == Hearing.listening || _r.state == Hearing.checking) return;
    try {
      await _app.sound.reciteAyah(_app.reciter, widget.surah.id, _from + ayah + 1);
    } on AudioUnavailable {
      // no internet and not saved
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context), on = _r.state == Hearing.listening, right = _r.right;
    final (pose, says) = switch (_r.state) {
      Hearing.ready => ('point', t(s.bg('اضغط الميكروفون واقرأ', 'اضغطي الميكروفون واقرئي'), 'Press the microphone and recite')),
      Hearing.listening when _r.heard => ('listen', t(s.bg('أسمعك، أكمل', 'أسمعك، أكملي'), 'I hear you, go on')),
      Hearing.listening => ('listen', t('أستمع الآن', 'I am listening')),
      Hearing.checking => ('listen', t('لحظة واحدة', 'One moment')),
      Hearing.done when right => ('cheer', t(s.bg('تلاوة صحيحة، أحسنت يا ${s.name}', 'تلاوة صحيحة، أحسنت يا ${s.name}'), 'All correct, well done ${s.name}')),
      Hearing.done => (
        'wave',
        t(
          s.bg('الكلمات الحمراء تحتاج إعادة. المسها لتسمع آيتها', 'الكلمات الحمراء تحتاج إعادة. المسيها لتسمعي آيتها'),
          'Repeat the red words. Touch one to hear its ayah',
        ),
      ),
      Hearing.nothing => (
        'wave',
        t(
          s.bg('لم أسمع صوتك. قرب الهاتف واقرأ بصوت واضح', 'لم أسمع صوتك. قربي الهاتف واقرئي بصوت واضح'),
          'I did not hear you. Hold the phone closer and recite clearly',
        ),
      ),
      Hearing.denied => (
        'wave',
        t('الميكروفون مغلق. يفتحه الوالدان من إعدادات الهاتف', 'The microphone is off. A parent can turn it on in the phone\'s settings'),
      ),
      Hearing.offline => ('wave', t('نحتاج إلى الإنترنت لسماع التلاوة', 'Hearing a recitation needs the internet')),
      Hearing.failed => ('wave', t('لا يستطيع هذا الهاتف فحص التلاوة الآن', 'This phone cannot check a recitation now')),
    };
    final bad = const {Hearing.denied, Hearing.offline, Hearing.failed}.contains(_r.state);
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
                      PartChips(surah: widget.surah, ay: widget.ay ?? PartChips.here(app, widget.surah), from: _from, to: _to - 1, onPick: _part),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                          decoration: BoxDecoration(
                            color: mushaf,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: right ? good : Colors.white, width: 5),
                            boxShadow: [BoxShadow(color: ink.withValues(alpha: .13), blurRadius: 18, offset: const Offset(0, 8))],
                          ),
                          child: LayoutBuilder(builder: (_, box) => _text(app, box)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                        child: TeacherSays(size: short ? 62 : 92, pose: pose, text: says, onTap: () {}),
                      ),
                      SizedBox(
                        height: short ? 116 : 158,
                        child: bad
                            ? _instead(app)
                            : Row(
                                children: [
                                  Expanded(
                                    child: RoundPic(
                                      picture: _hide ? 'r/ui-scroll' : 'r/ui-hide',
                                      label: _hide ? t('أظهر الآية', 'Show') : t('أخف الآية', 'Hide'),
                                      size: short ? 54 : 66,
                                      showLabel: true,
                                      onTap: () => setState(() => _hide = !_hide),
                                    ),
                                  ),
                                  _button(app, on, short ? 80 : 104),
                                  Expanded(
                                    child: RoundPic(
                                      picture: 'r/ui-hand',
                                      label: t('بالأزرار', 'Buttons'),
                                      size: short ? 54 : 66,
                                      showLabel: true,
                                      onTap: _self,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              if (right) const Positioned.fill(child: Confetti(count: 90)),
            ],
          ),
        ),
      ),
    );
  }

  /// The phone cannot hear the child now: the check with buttons does the same work.
  Widget _instead(App app) {
    final t = app.t, s = app.store, short = isShort(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          BigButton(text: t('أسمع لنفسي بالأزرار', 'Check myself with buttons'), picture: 'r/ui-hand', height: short ? 56 : 70, onTap: _self),
          BigButton(
            text: t(s.bg('أعد المحاولة', 'أعيدي المحاولة'), 'Try again'),
            height: short ? 42 : 52,
            color: const Color(0xFFE6EEF5),
            textColor: ink,
            onTap: _press,
          ),
        ],
      ),
    );
  }

  Widget _text(App app, BoxConstraints box) {
    final fit = (MediaQuery.sizeOf(context).width / 390).clamp(.8, 1.35), size = fitAyahs(verses, true, 46 * fit, box);
    final done = _r.state == Hearing.done, marks = _r.words;
    final last = marks.lastIndexWhere((w) => w);
    var at = 0;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
        child: Wrap(
          textDirection: TextDirection.rtl,
          alignment: WrapAlignment.center,
          spacing: size * .1,
          children: [
            for (final (i, v) in verses.indexed) ...[
              for (final w in wordsOf(v))
                () {
                  final k = at++, known = k < marks.length, ok = known && marks[k], no = known && done && !ok, hid = _hide && !ok && !done;
                  return GestureDetector(
                    key: k == last ? _here : null,
                    onTap: () => _listen(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: EdgeInsets.symmetric(horizontal: size * .12),
                      decoration: BoxDecoration(
                        color: hid
                            ? const Color(0xFFEFE4C4)
                            : no
                            ? const Color(0xFFFFDAD6)
                            : ok
                            ? const Color(0xFFD9F6EA)
                            : mushaf,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Semantics(
                        label: no ? app.t('$w، تحتاج إعادة', '$w, repeat it') : null,
                        child: Text(
                          w,
                          textDirection: TextDirection.rtl,
                          style: ayah(
                            size,
                            color: hid
                                ? ink.withValues(alpha: 0)
                                : no
                                ? _wrong
                                : ok
                                ? _right
                                : ink,
                          ).copyWith(decoration: no ? TextDecoration.underline : null, decorationColor: _wrong),
                        ),
                      ),
                    ),
                  );
                }(),
              Text(
                '﴿${arabicDigits('${_from + i + 1}')}﴾',
                textDirection: TextDirection.rtl,
                style: ayah(size * .8, color: gold),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _button(App app, bool on, double size) {
    final t = app.t, s = app.store, busy = _r.state == Hearing.checking;
    final again = _r.state == Hearing.done || _r.state == Hearing.nothing;
    final text = on
        ? t('انتهيت', 'I finished')
        : busy
        ? t('أستمع إلى آخر كلمة', 'Hearing the last word')
        : again
        ? t(s.bg('أعد المحاولة', 'أعيدي المحاولة'), 'Try again')
        : t('اسمع تلاوتي', 'Hear me recite');
    final ball = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? const Color(0xFFFFE1E1) : Colors.white,
        border: Border.all(color: on ? _wrong : app.world.acc, width: 6),
        boxShadow: [BoxShadow(color: ink.withValues(alpha: .25), blurRadius: 10, offset: const Offset(0, 6))],
      ),
      child: Image.asset(img('r/ui-mic'), width: size * .68, height: size * .68),
    );
    return Press(
      label: text,
      onTap: busy ? null : _press,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          on ? Floaty(amount: 0, tilt: 0, scale: .1, period: const Duration(milliseconds: 1100), child: ball) : Opacity(opacity: busy ? .6 : 1, child: ball),
          const SizedBox(height: 4),
          Text(text, style: white(19, h: 1.25)),
        ],
      ),
    );
  }
}
