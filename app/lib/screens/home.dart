import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import '../widgets/court.dart';
import '../widgets/fit.dart';
import '../widgets/gear.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'adhkar.dart';
import 'day.dart';
import 'draw.dart';
import 'games.dart';
import 'hadith.dart';
import 'after.dart';
import 'map.dart';
import 'meanings.dart';
import 'own.dart';
import 'parents.dart';
import 'printables.dart';
import 'ramadan.dart';
import 'stickers.dart';
import 'stories.dart';

/// The child's own place: today with one big button for the next step, and everything there is to learn.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNewChild});
  final VoidCallback onNewChild;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final _hero = GlobalKey<Hero3State>();
  late final _nudge = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Timer? _idle;
  int _calls = 0;

  /// Today, or everything to learn.
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    wanted.addListener(_go);
    WidgetsBinding.instance.addPostFrameCallback((_) => _greet());
  }

  void _greet() {
    if (!mounted) return;
    App.read(context).teacher.say(['أهلا', 'أنا معلمتك. اختر ما نفعله اليوم']);
    _wait();
  }

  /// If the child does nothing for a while, the big button waves and the teacher helps (twice at most).
  void _wait() {
    _idle?.cancel();
    _idle = Timer(const Duration(seconds: 12), () {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      _nudge.forward(from: 0);
      _hero.currentState?.jump();
      if (_calls++ < 2) {
        App.read(context).teacher.say(['اختر سورة لنحفظها معا خطوة بخطوة']);
        _wait();
      }
    });
  }

  @override
  void dispose() {
    wanted.removeListener(_go);
    _idle?.cancel();
    _nudge.dispose();
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    _idle?.cancel();
    App.read(context).sound.stop();
    await Navigator.push(context, rise<void>(page));
    if (!mounted) return;
    setState(() {});
    _wait();
  }

  void _go() {
    final to = wanted.value;
    if (to == null || !mounted) return;
    wanted.value = null;
    _dock(to);
  }

  void _dock(int i) {
    if (i < 2) {
      setState(() => _tab = i);
      return _wait();
    }
    _open(i == 2 ? const StoriesScreen() : const GamesScreen());
  }

  /// The road of the surahs, where the child chooses: to go on, to go over one, or a new one.
  void _memorize() => _open(const MapScreen());

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: [.48, 1], colors: [indigo, Color(0xFF7051A4)]),
      ),
      child: Column(
        children: [
          Expanded(
            child: SafeArea(bottom: false, child: Column560(child: _tab == 0 ? _today(App.of(context)) : _explore(App.of(context)))),
          ),
          Dock(at: _tab, onGo: _dock),
        ],
      ),
    ),
  );

  Widget _today(App app) => Column(
    children: [
      _top(app),
      Expanded(child: _arch(app)),
      _shelf(app),
    ],
  );

  /// The next step of the day behind one gold button, in a painted arch with the child in front.
  Widget _arch(App app) {
    final s = app.store, t = app.t, next = s.next(app.content), short = isShort(context);
    final eve = DateTime.now().hour >= 15;
    final steps = [
      (s.portionDone, 'r/rt-mem', t('الحفظ', 'Quran'), () => _open(const MapScreen())),
      (s.stepDone('h'), 'r/ui-scroll', t('الحديث', 'Hadith'), () => _open(const HadithScreen())),
      (s.stepDone('a'), 'r/rt-adhkar', t('الأذكار', 'Adhkar'), () => _open(const AdhkarScreen())),
      (s.playOpen, 'r/ty-box', t('اللعب', 'Play'), () => _open(const GamesScreen())),
    ];
    // open games come first: the child who finished, or whose parents opened them, sees the toys
    final now = s.playOpen ? 3 : steps.indexWhere((x) => !x.$1);
    final (text, sub, go) = switch (now) {
      1 => (t('أسمع الحديث', 'Listen to a hadith'), null as String?, steps[1].$4),
      2 => (eve ? t('أذكار المساء', 'Evening adhkar') : t('أذكار الصباح', 'Morning adhkar'), null, steps[2].$4),
      0 => (
        next == null ? t(s.bg('راجع سورك', 'راجعي سورك'), 'Review your surahs') : t('أحفظ القرآن', 'Memorize'),
        next == null ? null : t('سورة ${next.ar}', 'Surah ${next.en}'),
        _memorize,
      ),
      _ => (t('هيا نلعب', 'Let\'s play'), null, steps[3].$4),
    };
    final scene = switch (app.world.key) {
      'space' => 'sc-space',
      'football' => 'br-pitch',
      'garden' => 'sc-farm',
      'beads' => 'sc-sea',
      _ => eve ? 'sc-mosque' : 'br-street',
    };
    const edge = Color(0xFFFFC85C), low = Radius.circular(28);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: LayoutBuilder(
        builder: (_, box) {
          final h = box.maxHeight, w = box.maxWidth, top = Radius.elliptical(w / 2, h * .2), foot = short ? 86.0 : 112.0, room = h - foot;
          final shape = BorderRadius.only(topLeft: top, topRight: top, bottomLeft: low, bottomRight: low);
          final pic = now < 3 ? steps[now].$2 : 'r/ty-box';
          return Container(
            decoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(color: edge, width: 5),
              boxShadow: const [BoxShadow(color: Color(0xFFA4543D), offset: Offset(0, 6))],
              image: DecorationImage(image: AssetImage(img('r/$scene')), fit: BoxFit.cover),
            ),
            child: ClipRRect(
              borderRadius: shape,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // a wooden step under the picture
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: foot + 8,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, .14, .15, .26, .27, 1],
                          colors: [Color(0xFFFFCF7F), Color(0xFFE0A05A), Color(0xFF824239), Color(0xFF824239), Color(0xFFC27642), Color(0xFFBB5834)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: w * .06,
                    right: w * .06,
                    top: h * .12,
                    bottom: foot,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(colors: [Color(0xE6FFFDEA), Color(0x66FFFDEA), Color(0x00FFFDEA)], stops: [0, .5, 1]),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: w * .05,
                    bottom: foot - 6,
                    width: w * .56,
                    height: room * .62,
                    child: Press(
                      label: text,
                      onTap: go,
                      child: Floaty(
                        amount: 3,
                        tilt: .015,
                        child: now < 3
                            ? Image.asset(img(pic), alignment: Alignment.bottomCenter)
                            : Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Image.asset(img('r/ty-box'), alignment: Alignment.bottomCenter),
                                  Align(
                                    alignment: const Alignment(.3, -.25),
                                    child: FractionallySizedBox(heightFactor: .5, child: Image.asset(img('r/ty-bunny'))),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: w * .02,
                    bottom: foot - 14,
                    width: w * .38,
                    height: room * .66,
                    child: FittedBox(
                      alignment: Alignment.bottomCenter,
                      child: Hero3(
                        key: _hero,
                        look: s.look,
                        height: 300,
                        onTap: () {
                          app.teacher.praise();
                          _wait();
                        },
                      ),
                    ),
                  ),
                  Align(alignment: Alignment(0, short ? -.93 : -.88), child: _trail(app, steps, now, short ? 40 : 48)),
                  if (s.rewardDue)
                    PositionedDirectional(
                      top: h * .2,
                      end: 8,
                      child: Pulse(
                        child: RoundPic(
                          key: const ValueKey('reward'),
                          picture: 'r/ui-gift',
                          size: short ? 58 : 80,
                          showLabel: true,
                          label: t('مكافأتي', 'My reward'),
                          onTap: () => _open(const RewardScreen()),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: short ? 4 : 10,
                    child: AnimatedBuilder(
                      animation: _nudge,
                      builder: (_, c) {
                        final v = _nudge.value, a = v == 0 || v == 1 ? 0.0 : (1 - v) * .05 * ((v * 8).floor().isEven ? 1 : -1);
                        return Transform.rotate(angle: a, child: c);
                      },
                      child: BigButton(text: text, sub: sub, height: short ? 58 : 76, onTap: go),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// The four steps of the day: where the child is, and what is done. Each opens its place.
  Widget _trail(App app, List<(bool, String, String, VoidCallback)> steps, int now, double size) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(color: const Color(0xEA261E5E), borderRadius: BorderRadius.circular(40)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 9,
      children: [
        for (final (i, x) in steps.indexed)
          Press(
            label: x.$3,
            onTap: x.$4,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == now ? const Color(0xFFFFF7CC) : const Color(0xFFA2A0CC),
                    border: i == now ? Border.all(color: const Color(0xFFFFC952), width: 3) : null,
                  ),
                  child: Image.asset(img(x.$2)),
                ),
                if (x.$1 || i == 3)
                  PositionedDirectional(bottom: -5, end: -5, child: Image.asset(img(x.$1 ? 'r/ui-check' : 'r/ui-lock'), width: 22, height: 22)),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _top(App app) {
    final s = app.store, t = app.t, h = isShort(context) ? 48.0 : 54.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Press(
              label: t('الأطفال', 'Children'),
              onTap: _children,
              child: Row(
                spacing: 6,
                children: [
                  Container(
                    width: h,
                    height: h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFEEAB),
                      border: Border.all(color: const Color(0xFFF4AA52), width: 2),
                      image: DecorationImage(image: AssetImage(img(s.headOf(s.currentId)))),
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(s.name, maxLines: 1, style: disp(19, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            label: t('نجومي', 'My stars'),
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(img('r/ui-star'), width: 24, height: 24),
                const SizedBox(width: 3),
                Text(s.num(s.allStars(app.content)), style: disp(17, color: Colors.white, h: 1.2)),
                if (s.streak > 0 && MediaQuery.sizeOf(context).width > 370) ...[
                  const SizedBox(width: 8),
                  Image.asset(img('r/ui-flame'), width: 24, height: 24),
                  const SizedBox(width: 2),
                  Text(s.num(s.streak), style: disp(17, color: Colors.white, h: 1.2)),
                ],
              ],
            ),
          ),
          Press(
            label: s.muted ? t('شغل الصوت', 'Sound on') : t('اكتم الصوت', 'Mute'),
            onTap: () => setState(() {
              s.muted = !s.muted;
              if (s.muted) app.sound.stop();
            }),
            child: Container(
              width: h,
              height: h,
              decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(22)),
              child: Icon(s.muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: s.muted ? const Color(0xFFA32D43) : ink, size: 32),
            ),
          ),
          SettingsButton(
            onTap: () async {
              if (await askParents(context) && mounted) _open(const ParentsScreen());
            },
          ),
        ],
      ),
    );
  }

  /// My things, on a wooden shelf.
  Widget _shelf(App app) {
    final t = app.t, short = isShort(context), s = app.store;
    final d = [
      ('r/rt-wake', t('يومي', 'My day'), () => _open(const DayScreen())),
      ('n/ic-stickers', t('ملصقاتي', 'Stickers'), () => _open(const StickersScreen())),
      ('n/ic-draw', t('أرسم', 'Draw'), () => _open(const DrawingsScreen())),
      ('n/ic-print', t('أطبع', 'Print'), () => _open(const PrintablesScreen())),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [.62, .63, .67, .68, 1],
          colors: [Color(0x00FBD390), Color(0xFFFBD390), Color(0xFFE19A62), Color(0xFF9F5342), Color(0xFF8D4539)],
        ),
      ),
      child: Row(
        children: [
          for (final x in d)
            Expanded(
              child: Press(
                label: x.$2,
                onTap: x.$3,
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Image.asset(img(x.$1), height: short ? 52 : 82),
                        if (x.$1 == 'n/ic-stickers' && s.stickersWait)
                          PositionedDirectional(top: -4, end: -8, child: CountDot(s.stickersToPlace, size: short ? 21 : 25)),
                      ],
                    ),
                    SizedBox(
                      height: short ? 24 : 32,
                      child: FittedBox(
                        child: Text(x.$2, style: disp(19, color: Colors.white, h: 1.4)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Everything to learn, each behind one large picture.
  Widget _explore(App app) {
    final t = app.t, short = isShort(context);
    final d = [
      ('r/rt-mem', t('القرآن', 'Quran'), _memorize),
      ('r/ui-scroll', t('الحديث', 'Hadith'), () => _open(const HadithScreen())),
      ('r/rt-adhkar', t('الأذكار', 'Adhkar'), () => _open(const AdhkarScreen())),
      ('n/ic-tafsir', t('التفسير', 'Meanings'), () => _open(const MeaningsScreen())),
      ('', t('أسماء الله', 'Allah\'s names'), () => _open(const NamesScreen())),
      ('r/ic-ramadan', t('رمضان', 'Ramadan'), () => _open(const RamadanScreen())),
      if (app.store.isFriday) ('r/pr-1', t('الجمعة', 'Friday'), () => _open(const FridayScreen())),
    ];
    const looks = [
      (Color(0xFFFFFFFF), Color(0xFFFFEBAF), Color(0xFFC57146)),
      (Color(0xFFFFFFFF), Color(0xFFA5EEDF), Color(0xFF258481)),
      (Color(0xFFFFFFFF), Color(0xFFF8C3DD), Color(0xFFA14C83)),
    ];
    Widget tile(int i, {bool wide = false}) {
      final x = d[i], c = looks[i % 3], pic = x.$1.isEmpty ? const NameSky('الله') : Image.asset(img(x.$1)) as Widget;
      final word = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(x.$2, style: disp(24, h: 1.3)),
      );
      return Press(
        label: x.$2,
        onTap: x.$3,
        child: LayoutBuilder(
          builder: (_, box) => Container(
            margin: const EdgeInsets.all(7),
            padding: EdgeInsets.fromLTRB(10, wide ? 6 : box.maxHeight * .07, 10, 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.$1, c.$2]),
              borderRadius: wide
                  ? BorderRadius.circular(24)
                  : BorderRadius.vertical(top: Radius.elliptical(box.maxWidth * .44, box.maxHeight * .3), bottom: const Radius.circular(22)),
              boxShadow: [BoxShadow(color: c.$3, offset: const Offset(0, 5))],
            ),
            child: wide
                ? Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 14, children: [pic, word])
                : Column(
                    children: [
                      Expanded(child: AspectRatio(aspectRatio: 1.2, child: pic)),
                      SizedBox(height: short ? 30 : 40, child: word),
                    ],
                  ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(top: short ? 8 : 14, bottom: 2),
          child: Text(t('أكتشف', 'Explore'), style: white(short ? 26 : 32)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 0, 9, 8),
            child: Column(
              children: [
                for (var r = 0; r < 6; r += 2)
                  Expanded(
                    flex: 5,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tile(r)),
                        Expanded(child: tile(r + 1)),
                      ],
                    ),
                  ),
                if (d.length > 6)
                  Expanded(
                    flex: 2,
                    child: SizedBox(width: double.infinity, child: tile(6, wide: true)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _children() async {
    final app = App.read(context), s = app.store;
    final pick = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(app.t('من يتعلم الآن؟', 'Who is learning now?'), style: disp(24)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 18,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final id in s.childIds)
                      Press(
                        label: s.nameOf(id),
                        onTap: () => Navigator.pop(c, id),
                        child: Column(
                          children: [
                            Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: app.world.bg1,
                                border: Border.all(color: id == s.currentId ? app.world.acc : Colors.white, width: 5),
                                image: DecorationImage(image: AssetImage(img(s.headOf(id)))),
                              ),
                            ),
                            Text(s.nameOf(id), style: disp(18)),
                          ],
                        ),
                      ),
                    if (s.childIds.length < 3)
                      RoundPic(size: 86, picture: 'r/ui-plus', label: app.t('طفل آخر', 'Another child'), showLabel: true, onTap: () => Navigator.pop(c, 0)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (pick == null || pick == s.currentId || !mounted || !await askParents(context) || !mounted) return;
    if (pick == 0) {
      if (s.addChild()) widget.onNewChild();
    } else {
      s.switchTo(pick);
      _greet();
    }
  }
}
