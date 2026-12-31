import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import '../widgets/quran.dart';
import 'adhkar.dart';

/// One hadith: the picture, the teacher reads it and tells its meaning, then one question.
class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key, this.index, this.afterPortion = false});

  /// Today's hadith when nothing is chosen.
  final int? index;

  /// The child has just finished the portion of the day: a few happy words first.
  final bool afterPortion;
  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

enum _Stage { read, ask, done }

class _HadithScreenState extends State<HadithScreen> {
  late final App _app = App.read(context);
  late final Hadith _h = _app.content.hadithsIn(_app.store.isAr)[widget.index ?? _app.store.hadithNow(_app.content.hadiths.length)];
  _Stage _stage = _Stage.read;

  /// 1 while the hadith is read, 2 while its meaning is told, 0 in silence.
  int _part = 0, _turn = 0;
  bool _heard = false;
  int _wrong = 0;
  late bool _cheer = widget.afterPortion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _turn++;
    _app.sound.stop();
    super.dispose();
  }

  Future<void> _start() async {
    if (widget.afterPortion) {
      final my = ++_turn;
      Timer(const Duration(milliseconds: 3500), () {
        if (mounted) setState(() => _cheer = false);
      });
      _app.sound.fx(Fx.clap);
      await Future.any([
        _app.teacher.say(['بارك الله فيك']),
        Future<void>.delayed(const Duration(seconds: 4)),
      ]);
      if (!mounted || my != _turn) return;
    }
    await _read();
  }

  /// Hadiths 8 and 14 (number from 0): title, who told it, the whole words, source; Arabic and English.
  static const _full = {
    7: (
      'الحديث الثامن كاملا',
      'Hadith 8 in full',
      'عن عبد الله بن عمر رضي الله عنهما، أن رسول الله صلى الله عليه وسلم قال:',
      'Abdullah ibn Umar reported that the Prophet said:',
      'أمرت أن أقاتل الناس حتى يشهدوا أن لا إله إلا الله وأن محمدا رسول الله، ويقيموا الصلاة، ويؤتوا الزكاة، فإذا فعلوا ذلك عصموا مني دماءهم وأموالهم إلا بحق الإسلام، وحسابهم على الله',
      'البخاري 25، ومسلم 22',
      'Al-Bukhari 25, Muslim 22',
    ),
    13: (
      'الحديث الرابع عشر كاملا',
      'Hadith 14 in full',
      'عن عبد الله بن مسعود رضي الله عنه، قال رسول الله صلى الله عليه وسلم:',
      'Abdullah ibn Masud reported that the Prophet said:',
      'لا يحل دم امرئ مسلم إلا بإحدى ثلاث: الثيب الزاني، والنفس بالنفس، والتارك لدينه المفارق للجماعة',
      'البخاري 6878، ومسلم 1676',
      'Al-Bukhari 6878, Muslim 1676',
    ),
  };

  /// Of these two the child sees a part of the words and what they teach; the whole text opens with the parents' code.
  Future<void> _whole() async {
    _quiet();
    final (ar, en, fromAr, fromEn, words, srcAr, srcEn) = _full[_h.i]!;
    if (!await askParents(context) || !mounted) return;
    await showCard<void>(context, (c) {
      final app = App.of(c), t = app.t;
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(t(ar, en), textAlign: TextAlign.center, style: disp(23)),
          Text(t(fromAr, fromEn), textAlign: TextAlign.center, style: txt(16)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: mushaf,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: mushafEdge, width: 3),
            ),
            child: Text(words, textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: disp(20, h: 1.6)),
          ),
          Text(t(srcAr, srcEn), style: txt(13, color: mute)),
          Text(t('اشرحوه لطفلكم بما يناسب عمره.', 'Explain it in words that suit your child\'s age.'), textAlign: TextAlign.center, style: txt(16)),
          BigButton(text: t('إغلاق', 'Close'), height: 54, onTap: () => Navigator.pop(c)),
        ],
      );
    });
  }

  Future<void> _read({bool whole = true}) async {
    final my = ++_turn;
    if (_h.voice != null) {
      setState(() => _part = 1);
      final ok = await _app.sound.voice(_h.voice!);
      if (!mounted || my != _turn) return;
      if (!ok) return setState(() => _part = 0);
    }
    if (whole && _h.meaningVoice != null) {
      setState(() => _part = 2);
      await _app.sound.voice(_h.meaningVoice!);
      if (!mounted || my != _turn) return;
    }
    setState(() {
      _part = 0;
      _heard = true;
    });
  }

  void _quiet() {
    _turn++;
    _app.sound.stop();
    setState(() => _part = 0);
  }

  void _ask() {
    _quiet();
    setState(() => _stage = _Stage.ask);
  }

  void _answer(Hadith x) {
    if (x.i != _h.i) {
      _quiet();
      _app.sound.fx(Fx.no);
      _app.teacher.tryAgain();
      setState(() => _wrong++);
      return;
    }
    _quiet();
    _app.sound.fx(Fx.ok);
    _app.store.hadithLearned(_h.i);
    setState(() => _stage = _Stage.done);
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t;
    return Scaffold(
      body: Sky(
        place: 'sc-space',
        child: Stack(
          children: [
            SafeArea(
              child: Column560(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  child: KeyedSubtree(
                    key: ValueKey(_stage),
                    child: switch (_stage) {
                      _Stage.read => _reading(app),
                      _Stage.ask => _question(app),
                      _Stage.done => WinView(
                        title: t('أحسنت يا ${app.store.name}', 'Well done ${app.store.name}'),
                        sub: _h.meaning,
                        picture: 'n/badge-medal',
                        lines: const ['ما شاء الله', 'أحسنت'],
                        button: app.store.stepDone('a') ? t('تم', 'Done') : t('الآن الأذكار', 'Now the adhkar'),
                        buttonPicture: app.store.stepDone('a') ? 'r/ui-check' : 'n/ic-adhkar',
                        onTap: () => app.store.stepDone('a') ? Navigator.pop(context) : Navigator.pushReplacement(context, rise<void>(const AdhkarScreen())),
                      ),
                    },
                  ),
                ),
              ),
            ),
            if (widget.afterPortion) const Positioned.fill(child: Confetti(count: 90)),
            if (_cheer)
              Positioned(
                left: 14,
                right: 14,
                top: MediaQuery.paddingOf(context).top + 64,
                child: IgnorePointer(
                  child: Column560(
                    child: Panel(
                      edge: app.world.acc,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Text(
                        t('بارك الله فيك يا ${app.store.name}، والآن حديث اليوم', 'Well done ${app.store.name}, now the hadith'),
                        textAlign: TextAlign.center,
                        style: disp(21),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _reading(App app) {
    final t = app.t, short = isShort(context), simple = _h.english ?? '';
    final listen = _h.voice != null || _h.meaningVoice != null, small = _h.text.length > 90 || simple.isNotEmpty;
    return Column(
      children: [
        TopBar(
          title: _h.title,
          sub: Text(app.store.of(_h.i + 1, app.content.hadiths.length), style: white(15, w: FontWeight.w600, h: 1.2)),
          end: RoundPic(
            picture: 'r/ui-scroll',
            size: short ? 48 : 56,
            label: t('كل الأحاديث', 'All hadiths'),
            onTap: () => Navigator.pushReplacement(context, rise<void>(const HadithsScreen())),
          ),
        ),
        Expanded(
          flex: small ? 6 : 8,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 7,
                  child: Center(child: Framed(_h.picture, ratio: 800 / 520)),
                ),
                Expanded(
                  flex: 3,
                  child: !listen
                      ? Image.asset(img('r/tch-point'), alignment: Alignment.bottomCenter)
                      : Press(
                          label: _part == 0 ? t('أسمعه مرة أخرى', 'Hear it again') : t('توقف', 'Pause'),
                          onTap: _part == 0 ? _read : _quiet,
                          child: Column(
                            children: [
                              Expanded(child: Image.asset(img('r/tch-point'), alignment: Alignment.bottomCenter)),
                              Container(
                                height: short ? 36 : 44,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: paper,
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(color: goldLine, width: 2),
                                ),
                                child: FittedBox(
                                  child: Row(
                                    spacing: 6,
                                    children: [
                                      Image.asset(img(_part == 0 ? 'r/ui-headphones' : 'r/ui-pause'), width: 32),
                                      Text(_part == 0 ? t('استمع', 'Listen') : t('توقف', 'Pause'), style: disp(20, h: 1.2)),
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
        Expanded(
          flex: 14,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            decoration: BoxDecoration(
              color: paper,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _part == 0 ? const Color(0xFFFFC85C) : sun, width: 5),
              boxShadow: const [BoxShadow(color: Color(0xFFA4543D), offset: Offset(0, 5))],
            ),
            child: Column(
              children: [
                if (_h.text.isNotEmpty)
                  Expanded(
                    flex: simple.isEmpty ? 7 : 6,
                    child: FitText(
                      _h.text,
                      dir: TextDirection.rtl,
                      max: 36,
                      min: simple.isEmpty ? 15 : 12,
                      style: (z) => disp(z, color: _part == 1 ? teal : ink, h: 1.6),
                    ),
                  ),
                if (_h.text.isNotEmpty) const Divider(height: 16, thickness: 2, color: goldLine),
                Expanded(
                  flex: simple.isEmpty ? 5 : 8,
                  child: FitText(
                    simple.isEmpty ? 'المعنى: ${_h.meaning}' : '$simple ${_h.meaning}',
                    max: 24,
                    min: 11,
                    style: (z) => txt(z, color: _part == 2 ? teal : ink, h: simple.isEmpty ? 1.5 : 1.35),
                    // in English: the hadith in simple words, then what we do
                    spans: simple.isEmpty
                        ? [
                            const TextSpan(
                              text: 'المعنى: ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            TextSpan(text: _h.meaning),
                          ]
                        : [
                            TextSpan(text: '$simple\n'),
                            TextSpan(
                              text: _h.meaning,
                              style: const TextStyle(color: teal, fontWeight: FontWeight.w600),
                            ),
                          ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_full.containsKey(_h.i))
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: ActionTile(
              picture: 'n/ic-parents',
              text: t('للوالدين: نص الحديث كاملا', 'Parents: the full hadith'),
              wide: true,
              height: short ? 42 : 52,
              onTap: _whole,
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, short ? 6 : 12),
          child: Pulse(
            on: _heard,
            child: BigButton(text: t('فهمت', 'I got it'), picture: 'r/ui-check', height: short ? 56 : 80, onTap: _ask),
          ),
        ),
      ],
    );
  }

  Widget _question(App app) {
    final t = app.t, all = app.content.hadithsIn(app.store.isAr), j = (_h.i * 7 + 3) % all.length;
    final other = all[j == _h.i ? (_h.i + 1) % all.length : j], options = _h.i.isOdd ? [_h, other] : [other, _h];
    return Column(
      children: [
        TopBar(
          title: t('ماذا نتعلم من هذا الحديث؟', 'What do we learn from it?'),
          onBack: () => setState(() => _stage = _Stage.read),
          end: _h.voice == null
              ? null
              : RoundPic(picture: 'r/ui-ear', size: isShort(context) ? 48 : 56, label: t('أسمع الحديث', 'Hear the hadith'), onTap: () => _read(whole: false)),
        ),
        for (final x in options)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Shake(
                times: x == other ? _wrong : 0,
                child: Press(
                  label: x.meaning,
                  onTap: () => _answer(x),
                  child: _Illustration(
                    picture: x.picture,
                    edge: x == other && _wrong > 0 ? const Color(0xffed846e) : goldLine,
                    captionFraction: isShort(context) ? .37 : .3,
                    caption: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Row(
                        children: [
                          if (x.meaningVoice != null) ...[
                            RoundPic(
                              picture: 'r/ui-ear',
                              size: 48,
                              label: t('اسمع', 'Listen'),
                              onTap: () {
                                _turn++;
                                app.sound.voice(x.meaningVoice!);
                              },
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: FitText(x.meaning, max: 26, min: 10, style: (s) => disp(s, w: FontWeight.w600, h: 1.4)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A full-width picture with its own readable caption, shared by the library and quiz.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.picture, required this.caption, required this.captionFraction, this.edge = goldLine, this.current = false, this.badge});
  final String picture;
  final Widget caption;
  final Widget? badge;
  final double captionFraction;
  final Color edge;
  final bool current;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final radius = BorderRadius.circular(box.maxWidth > 260 ? 28 : 20);
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: radius,
          color: current ? sun : paper,
          boxShadow: const [BoxShadow(color: wood, offset: Offset(0, 4))],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: edge, width: current ? 4 : 2.5),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(img(picture), fit: BoxFit.cover),
                  if (badge != null) PositionedDirectional(top: 5, start: 5, child: badge!),
                ],
              ),
            ),
            SizedBox(height: box.maxHeight * captionFraction, child: caption),
          ],
        ),
      );
    },
  );
}

/// All forty-two hadiths as pictures, in pages.
class HadithsScreen extends StatelessWidget {
  const HadithsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), s = app.store, all = app.content.hadithsIn(s.isAr);
    final current = s.hadithNow(all.length);
    return Scaffold(
      body: Sky(
        place: 'sc-space',
        child: SafeArea(
          child: Column560(
            max: 900,
            child: Column(
              children: [
                TopBar(title: app.t('أحاديثي', 'My hadiths')),
                Expanded(
                  child: Pages(
                    count: all.length,
                    first: current,
                    tile: isShort(context) ? const Size(130, 120) : const Size(160, 160),
                    maxCols: 4,
                    item: (_, i) {
                      final h = all[i], done = s.hadithKnown(i), active = i == current;
                      return Press(
                        label: h.title,
                        onTap: () => Navigator.pushReplacement(context, rise<void>(HadithScreen(index: i))),
                        child: _Illustration(
                          picture: h.picture,
                          current: active,
                          captionFraction: .30,
                          edge: active
                              ? sun
                              : done
                              ? good
                              : goldLine,
                          badge: Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: indigo,
                              shape: BoxShape.circle,
                              border: Border.all(color: active ? sun : paper, width: 2),
                            ),
                            child: Text(s.num(i + 1), style: white(16, h: 1.15)),
                          ),
                          caption: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            child: Row(
                              children: [
                                if (done || active) Image.asset(img(done ? 'r/ui-check' : 'r/ui-play'), width: 26),
                                Expanded(child: FitText(h.title, lines: 2, max: 19, min: 9, style: (z) => disp(z, h: 1.15))),
                              ],
                            ),
                          ),
                        ),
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
}
