import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/play.dart';
import '../core/sound.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/court.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/pin.dart';
import '../widgets/timed.dart';
import 'after.dart';
import 'draw.dart';
import 'levels.dart';
import 'play.dart';
import 'room_boy.dart';
import 'salah.dart';
import 'shops.dart';
import 'sports.dart';
import 'web_game.dart';

/// The 3D games run in a web view, so they are only on phones, not in the browser copy.
final webGames = <(String, String, String, String, Widget Function())>[
  ('funk', 'فنك', 'Funk', 'n/ic-game-funk', () => const WebGameScreen.funk()),
  ('river', 'نهر فنك', 'Funk\'s River', 'n/ic-game-river', () => const WebGameScreen.river()),
];

final drawGame = ('draw', 'أرسم وألون', 'Draw', 'n/ic-draw', () => const DrawingsScreen() as Widget);
final afterGame = ('after', 'أذكار بعد الصلاة', 'After the prayer', 'r/rt-adhkar', () => const AfterScreen() as Widget);
final roomGame = ('room', 'غرفتي', 'My room', 'r/gr-closet', () => const RoomScreen() as Widget);
final boyRoomGame = ('room', 'غرفتي', 'My room', 'r/bo-closet', () => const RoomScreen() as Widget);

/// key, Arabic, English, picture, the game.
final gameList = <(String, String, String, String, Widget Function())>[
  ('balloons', 'بالونات التعلم', 'Learning balloons', 'n/ic-game-balloons', () => const BalloonsScreen()),
  ('football', 'كرة القدم', 'Football', 'n/ic-game-afoot', () => const FootballScreen()),
  ('basket', 'كرة السلة', 'Basketball', 'n/ic-game-abask', () => const BasketScreen()),
  ('run', 'سباق التعلم', 'Learning run', 'n/ic-game-arun', () => const RunScreen()),
  ('ice', 'متجر المثلجات', 'Ice cream shop', 'n/ic-game-ice', () => const IceScreen()),
  ('juice', 'عصير الفواكه', 'Juice bar', 'n/ic-game-juice', () => const JuiceScreen()),
  ('pairs', 'الأزواج', 'Matching pairs', 'n/ic-game-pairs', () => const PairsScreen()),
  ('count', 'كم العدد؟', 'How many?', 'n/ic-game-count', () => const CountScreen()),
  ('wudu', 'خطوات الوضوء', 'Wudu steps', 'n/ic-game-wudu', () => const WuduScreen()),
  ('pray', 'أتعلم الوضوء والصلاة', 'I learn wudu and prayer', 'r/rt-pray', () => const SalahScreen()),
  ('odd', 'المختلف', 'Odd one out', 'n/ic-game-odd', () => const OddScreen()),
  ('next', 'ماذا بعد؟', 'What comes next?', 'n/ic-game-next', () => const NextScreen()),
  ('seq', 'تذكر الترتيب', 'Remember the order', 'n/ic-game-seq', () => const OrderScreen()),
];

/// What opens for a game: the level the child has reached. Its number on the tile opens the map of all levels.
Widget gameDoor((String, String, String, String, Widget Function()) g, AppStore s) {
  final id = levelIds[g.$1];
  return id == null ? g.$5() : Level.of(id, s.levelsOpen(id) - 1, g.$5);
}

/// All games on one screen. Closed until the three steps of the day are done, or a parent opens them.
class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});
  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  /// The open box of the toy shelf. The app remembers it until it is closed.
  static int _box = 0;

  /// Four boxes, so that each shows a few large pictures.
  static List<List<(String, String, String, String, Widget Function())>> _boxes(AppStore s) {
    List<(String, String, String, String, Widget Function())> pick(List<String> k) => [for (final x in k) gameList.firstWhere((g) => g.$1 == x)];
    return [
      [
        s.girl ? roomGame : boyRoomGame,
        if (!kIsWeb) ...webGames,
        drawGame,
        ...pick(['ice', 'juice']),
      ],
      pick(['pairs', 'odd', 'seq', 'count', 'next']),
      pick(['balloons', 'football', 'basket', 'run']),
      [
        ...pick(['pray', 'wudu']),
        afterGame,
      ],
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = App.read(context);
      if (!app.store.closedByParent) app.teacher.say([app.store.playOpen ? 'اختر لعبة تحبها' : 'أكمل خطوات اليوم أولا ثم نلعب']);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, box = _boxes(s)[_box], short = isShort(context);
    return Timed(
      'games',
      child: ParentsLeave(
        child: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Sky(
                  place: 'br-room-pm',
                  child: SafeArea(
                    bottom: false,
                    child: Column560(
                      max: 760,
                      child: Column(
                        children: [
                          TopBar(title: t('ألعب', 'Play')),
                          if (s.playOpen)
                            Picks(
                              at: _box,
                              onPick: (i) {
                                setState(() => _box = i);
                                if (i == 2) app.teacher.say(['ماذا تحب أن تتعلم باللعب اليوم']);
                              },
                              items: [
                                ('n/ic-games', t('ألعاب', 'Toys')),
                                ('n/ic-game-next', t('أفكر', 'Think')),
                                ('n/ic-game-balloons', t('أتعلم', 'Learn')),
                                ('r/pr-1', t('أصلي', 'Pray')),
                              ],
                            ),
                          if (s.playOpen && _box == 2) _topics(app),
                          Expanded(
                            child: s.playOpen
                                ? Pages(
                                    key: ValueKey(_box),
                                    count: box.length,
                                    slim: true,
                                    tile: short ? const Size(120, 112) : const Size(140, 150),
                                    maxCols: 2,
                                    tall: 1.15,
                                    item: (_, i) => _tile(context, app, box[i], i),
                                  )
                                : _closed(app),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Dock(at: 3, onGo: (i) => goPlace(context, i)),
            ],
          ),
        ),
      ),
    );
  }

  /// What to learn in the balloons, the ball games and the run. The last choice is remembered.
  Widget _topics(App app) {
    final short = isShort(context), w = short ? 48.0 : 58.0;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: goldLine, width: 2),
      ),
      child: Row(
        children: [
          for (final x in topics)
            Expanded(
              child: Press(
                label: app.t(x.$2, x.$3),
                fx: Fx.pop,
                onTap: () => setState(() => app.store.topic = x.$1),
                child: Container(
                  height: w + 18,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: app.store.topic == x.$1 ? sun : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      Expanded(child: TopicPicture(x.$1)),
                      SizedBox(height: 20, child: FitText(app.t(x.$2, x.$3), lines: 1, max: 14, min: 7, style: (z) => disp(z, h: 1.3))),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, App app, (String, String, String, String, Widget Function()) g, int i) {
    final name = app.t(g.$2, g.$3), room = g.$1 == 'room', id = levelIds[g.$1];
    final tile = Press(
      label: name,
      onTap: () => _go(gameDoor(g, app.store)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE6F6FF), Color(0xFFFFFDF6), Color(0xFFFFF3D2)],
          ),
          image: room ? DecorationImage(image: AssetImage(img('r/br-room-am')), fit: BoxFit.cover) : null,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: room ? goldLine : Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Color(0xFFC57146), offset: Offset(0, 5))],
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Floaty(
                  amount: 2,
                  tilt: .02,
                  period: Duration(milliseconds: 2600 + 170 * i),
                  child: Image.asset(img(room ? 'r/ch-${app.store.look}' : g.$4), width: double.infinity),
                ),
              ),
            ),
            Container(
              height: isShort(context) ? 32 : 42,
              color: room ? const Color(0xEEFFF8E7) : null,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FitText(name, lines: 1, max: 23, min: 11, style: (z) => disp(z, h: 1.3)),
            ),
          ],
        ),
      ),
    );
    if (id == null) return tile;
    return Stack(
      fit: StackFit.expand,
      children: [
        tile,
        PositionedDirectional(
          top: 4,
          start: 4,
          child: Press(
            key: ValueKey('levels-${g.$1}'),
            label: '$name: ${app.t('كل المراحل', 'All levels')}',
            onTap: () => _go(LevelMap(id: id, title: (g.$2, g.$3), game: g.$5)),
            child: SizedBox(
              width: 46,
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(img('r/ui-star')),
                  Text(app.store.num(app.store.levelsOpen(id)), style: disp(18, h: 1.5)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The number of the level may have grown when the child comes back.
  void _go(Widget page) => Navigator.push(context, rise<void>(page)).then((_) {
    if (mounted) setState(() {});
  });

  Widget _closed(App app) {
    final t = app.t, s = app.store;
    final steps = [
      (s.portionDone, 'n/ic-quran', t('الحفظ', 'Quran')),
      (s.stepDone('h'), 'n/ic-hadith', t('الحديث', 'Hadith')),
      (s.stepDone('a'), 'n/ic-adhkar', t('الأذكار', 'Adhkar')),
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: Floaty(child: Image.asset(img('r/ui-lock'), fit: BoxFit.contain)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              s.closedByParent
                  ? t('أغلق والداك الألعاب اليوم، ونلعب غدا إن شاء الله', 'Your parents closed the games today. We play tomorrow')
                  : t(s.bg('أكمل خطوات اليوم أولا ثم نلعب', 'أكملي خطوات اليوم أولا ثم نلعب'), 'Finish today\'s steps, then we play'),
              textAlign: TextAlign.center,
              style: white(24),
            ),
          ),
          Row(
            children: [
              for (final x in steps)
                Expanded(
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 74,
                            height: 74,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(shape: BoxShape.circle, color: x.$1 ? const Color(0xFFD3F7EA) : Colors.white),
                            child: Image.asset(img(x.$2)),
                          ),
                          if (x.$1) PositionedDirectional(bottom: -4, end: -4, child: Image.asset(img('r/ui-check'), width: 32, height: 32)),
                        ],
                      ),
                      Text(x.$3, style: white(18, w: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          BigButton(
            text: s.closedByParent ? t('رجوع', 'Back') : t('هيا نكملها', 'Let\'s finish them'),
            picture: 'r/ui-play',
            height: isShort(context) ? 62 : 82,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
