import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import 'adhkar.dart';
import 'day.dart';
import 'draw.dart';
import 'games.dart';
import 'hadith.dart';
import 'after.dart';
import 'map.dart';
import 'own.dart';
import 'parents.dart';
import 'printables.dart';
import 'ramadan.dart';
import 'stickers.dart';
import 'stories.dart';

/// The child's own place: the character, one big button for the next step, and picture doors.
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

  @override
  void initState() {
    super.initState();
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
    _idle?.cancel();
    _nudge.dispose();
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    _idle?.cancel();
    App.read(context).sound.stop();
    await Navigator.push(context, rise<void>(page));
    if (mounted) _wait();
  }

  /// The road of the surahs, where the child chooses: to go on, to go over one, or a new one.
  void _memorize() => _open(const MapScreen());

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), s = app.store, t = app.t, next = s.next(app.content);
    final steps = [
      (s.portionDone, 'n/ic-quran', t('الحفظ', 'Quran')),
      (s.stepDone('h'), 'n/ic-hadith', t('الحديث', 'Hadith')),
      (s.stepDone('a'), 'n/ic-adhkar', t('الأذكار', 'Adhkar')),
      (s.playOpen, 'n/ic-games', t('اللعب', 'Play')),
    ];
    final now = steps.indexWhere((x) => !x.$1);
    return Scaffold(
      body: Sky(
        scene: true,
        child: SafeArea(
          child: Column560(
            child: Column(
              children: [
                _top(app),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: TeacherSays(
                    size: isShort(context) ? 58 : 84,
                    text: t(
                      'أهلا يا ${s.name}، ${now == 0 ? 'هيا نحفظ' : 'أحسنت اليوم'}',
                      'Hello ${s.name}, ${now == 0 ? 'let\'s memorize' : 'well done today'}',
                    ),
                    onTap: _greet,
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, c) => Stack(
                      fit: StackFit.expand,
                      children: [
                        const Twinkles(),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Hero3(
                            key: _hero,
                            look: s.look,
                            height: (c.maxHeight * .97).clamp(90, 420),
                            onTap: () {
                              app.teacher.praise();
                              _wait();
                            },
                          ),
                        ),
                        if (s.rewardDue)
                          PositionedDirectional(
                            top: 0,
                            end: 10,
                            child: Pulse(
                              child: RoundPic(
                                key: const ValueKey('reward'),
                                picture: 'r/ui-gift',
                                size: isShort(context) ? 64 : 92,
                                showLabel: true,
                                label: t('مكافأتي', 'My reward'),
                                onTap: () => _open(const RewardScreen()),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                  child: Panel(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                    radius: 32,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _path(app, steps, now),
                        const SizedBox(height: 12),
                        AnimatedBuilder(
                          animation: _nudge,
                          builder: (_, c) {
                            final v = _nudge.value, a = v == 0 || v == 1 ? 0.0 : (1 - v) * .05 * ((v * 8).floor().isEven ? 1 : -1);
                            return Transform.rotate(angle: a, child: c);
                          },
                          child: Floaty(amount: 0, tilt: 0, scale: .025, period: const Duration(milliseconds: 1800), child: _go(app, now, next)),
                        ),
                      ],
                    ),
                  ),
                ),
                _doors(app),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One large button that always leads to the next step of the day.
  Widget _go(App app, int now, Surah? next) {
    final t = app.t, s = app.store;
    final (text, sub, pic, f) = switch (now) {
      1 => (
        t('حديث اليوم', 'Today\'s hadith'),
        app.content.hadithsIn(s.isAr)[s.hadithNow(app.content.hadiths.length)].title,
        'n/ic-hadith',
        () => _open(const HadithScreen()),
      ),
      2 => (t('أذكار اليوم', 'Today\'s adhkar'), null, 'n/ic-adhkar', () => _open(const AdhkarScreen())),
      0 => (
        next == null ? t(s.bg('راجع سورك', 'راجعي سورك'), 'Review your surahs') : t('هيا نحفظ', 'Let\'s memorize'),
        next == null ? null : t(s.bg('اختر السورة', 'اختاري السورة'), 'Choose a surah'),
        'r/ui-play',
        _memorize,
      ),
      _ => (t('هيا نلعب', 'Let\'s play'), null, 'n/ic-games', () => _open(const GamesScreen())),
    };
    return BigButton(text: text, sub: sub, picture: pic, height: isShort(context) ? 60 : 82, onTap: f);
  }

  Widget _top(App app) {
    final s = app.store, t = app.t;
    Widget chip(String pic, String text, String label) => Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(6, 3, 12, 3),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .9), borderRadius: BorderRadius.circular(99)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(img(pic), width: 28, height: 28),
            const SizedBox(width: 4),
            Text(text, style: disp(19, h: 1.2)),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          Press(
            label: t('الأطفال', 'Children'),
            onTap: _children,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: app.world.acc, width: 3),
                image: DecorationImage(image: AssetImage(img(s.headOf(s.currentId)))),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Press(
            label: t('ملصقاتي', 'My stickers'),
            onTap: () => _open(const StickersScreen()),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                chip('r/ui-star', s.num(s.allStars(app.content)), t('نجومي', 'My stars')),
                if (s.stickersWait) PositionedDirectional(top: -8, start: -8, child: Floaty(amount: 2, child: Image.asset(img('r/ui-gift'), width: 26))),
              ],
            ),
          ),
          if (s.streak > 0) ...[const SizedBox(width: 6), chip('r/ui-flame', s.num(s.streak), t('أيام متتالية', 'Days in a row'))],
          const Spacer(),
          RoundPic(
            picture: 'n/ic-parents',
            label: t('الوالدان', 'Parents'),
            onTap: () async {
              if (await askParents(context) && mounted) _open(const ParentsScreen());
            },
          ),
        ],
      ),
    );
  }

  Widget _path(App app, List<(bool, String, String)> steps, int now) => Stack(
    children: [
      Positioned(
        top: 27,
        left: 44,
        right: 44,
        child: Container(
          height: 8,
          decoration: BoxDecoration(color: app.world.line, borderRadius: BorderRadius.circular(9)),
        ),
      ),
      Row(
        children: [
          for (final (i, x) in steps.indexed)
            Expanded(
              child: Press(
                label: x.$3,
                onTap: switch (i) {
                  0 => () => _open(const MapScreen()),
                  1 => () => _open(const HadithScreen()),
                  2 => () => _open(const AdhkarScreen()),
                  _ => () => _open(const GamesScreen()),
                },
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: x.$1 ? const Color(0xFFD3F7EA) : Colors.white,
                            border: Border.all(
                              color: x.$1
                                  ? good
                                  : i == now
                                  ? app.world.acc
                                  : app.world.line,
                              width: 4,
                            ),
                          ),
                          child: Image.asset(img(x.$2)),
                        ),
                        if (x.$1 || i == 3)
                          PositionedDirectional(bottom: -4, end: -6, child: Image.asset(img(x.$1 ? 'r/ui-check' : 'r/ui-lock'), width: 28, height: 28)),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(x.$3, style: disp(16, w: FontWeight.w600, h: 1.3)),
                  ],
                ),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _doors(App app) {
    final t = app.t;
    final d = [
      ('n/ic-stories', t('القصص', 'Stories'), () => _open(const StoriesScreen())),
      ('n/ic-habits', t('يومي', 'My day'), () => _open(const DayScreen())),
      ('n/ic-draw', t('الرسم', 'Drawing'), () => _open(const DrawingsScreen())),
      ('n/ic-print', t('المطبوعات', 'Printables'), () => _open(const PrintablesScreen())),
      ('n/ic-stickers', t('ملصقاتي', 'Stickers'), () => _open(const StickersScreen())),
      ('r/ic-ramadan', t('رمضان', 'Ramadan'), () => _open(const RamadanScreen())),
      ('', t('أسماء الله', 'Allah\'s names'), () => _open(const NamesScreen())),
      if (app.store.isFriday) ('r/pr-1', t('الجمعة', 'Friday'), () => _open(const FridayScreen())),
    ];
    // all of them are on the screen, four in a row: nothing is cut at the edge
    final short = isShort(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, short ? 4 : 8, 8, short ? 4 : 8),
      child: Column(
        children: [
          for (final row in [d.sublist(0, 4), d.sublist(4)])
            Row(
              children: [
                for (final x in row)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(short ? 2 : 3),
                      child: Press(
                        label: x.$2,
                        onTap: x.$3,
                        child: Container(
                          height: short ? 60 : 82,
                          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .94),
                            borderRadius: BorderRadius.circular(short ? 18 : 22),
                            boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: x.$1.isEmpty
                                    ? const NameSky('الله')
                                    : x.$1 == 'n/ic-stickers' && app.store.stickersWait
                                    // so many stickers wait to be put in the album
                                    ? Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Image.asset(img(x.$1)),
                                          PositionedDirectional(top: -8, end: -12, child: CountDot(app.store.stickersToPlace, size: short ? 21 : 25)),
                                        ],
                                      )
                                    : Image.asset(img(x.$1)),
                              ),
                              SizedBox(
                                height: short ? 21 : 26,
                                child: FitText(
                                  x.$2,
                                  lines: 1,
                                  max: short ? 14 : 17,
                                  min: 8,
                                  style: (z) => disp(z, w: FontWeight.w600, h: 1.3),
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
        ],
      ),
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
