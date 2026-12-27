import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/play.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';
import '../widgets/timed.dart';
import 'levels.dart';
import 'play.dart';
import 'room.dart';
import 'room_boy.dart';
import 'salah.dart';
import 'shops.dart';
import 'sports.dart';
import 'web_game.dart';

/// The 3D games run in a web view, so they are only on phones, not in the browser copy.
final webGames = <(String, String, String, String, Widget Function())>[
  ('funk', 'فنك', 'Funk', 'r/cv-funk', () => const WebGameScreen.funk()),
  ('river', 'نهر فنك', 'Funk\'s River', 'r/cv-river', () => const WebGameScreen.river()),
];

final roomGame = ('room', 'غرفتي', 'My room', 'r/gr-closet', () => const RoomScreen() as Widget);
final boyRoomGame = ('room', 'غرفتي', 'My room', 'r/bo-closet', () => const BoyRoomScreen() as Widget);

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
  ('pray', 'أتعلم الصلاة', 'I learn to pray', 'r/rt-pray', () => const SalahScreen()),
  ('odd', 'المختلف', 'Odd one out', 'n/ic-game-odd', () => const OddScreen()),
  ('next', 'ماذا بعد؟', 'What comes next?', 'n/ic-game-next', () => const NextScreen()),
  ('seq', 'تذكر الترتيب', 'Remember the order', 'n/ic-game-seq', () => const OrderScreen()),
];

/// The games that ask about letters, numbers, shapes or colours.
const _learning = {'balloons', 'football', 'basket', 'run'};

/// What opens for a game: first what to learn, then the map of levels, where the game has them.
Widget gameDoor((String, String, String, String, Widget Function()) g) {
  final id = levelIds[g.$1];
  if (id == null) return g.$5();
  Widget map() => LevelMap(id: id, title: (g.$2, g.$3), game: g.$5);
  return _learning.contains(g.$1) ? TopicScreen(next: map) : map();
}

/// All games on one screen. Closed until the three steps of the day are done, or a parent opens them.
class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});
  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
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
    final app = App.of(context),
        t = app.t,
        s = app.store,
        all = [s.girl ? roomGame : boyRoomGame, ...gameList.take(4), if (!kIsWeb) ...webGames, ...gameList.skip(4)];
    return Timed(
      'games',
      child: Scaffold(
        body: Sky(
          child: SafeArea(
            child: Column560(
              max: 760,
              child: Column(
                children: [
                  TopBar(title: t('الألعاب', 'Games')),
                  Expanded(
                    child: s.playOpen
                        ? Pages(
                            count: all.length,
                            tile: isShort(context) ? const Size(88, 110) : const Size(104, 130),
                            maxCols: 3,
                            item: (_, i) => _tile(context, app, all[i], i),
                          )
                        : _closed(app),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _tints = [Color(0xFFFFE7A8), Color(0xFFFFD6E5), Color(0xFFD8F5DC), Color(0xFFCDEBFF), Color(0xFFE7DBFF), Color(0xFFD2F4F0)];

  Widget _tile(BuildContext context, App app, (String, String, String, String, Widget Function()) g, int i) {
    final name = app.t(g.$2, g.$3), cover = g.$4.contains('/cv-');
    return Press(
      label: name,
      onTap: () => Navigator.push(context, rise<void>(gameDoor(g))),
      child: Container(
        padding: cover ? EdgeInsets.zero : const EdgeInsets.fromLTRB(6, 8, 6, 4),
        decoration: BoxDecoration(
          color: _tints[i % _tints.length],
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .12), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Column(
          children: [
            Expanded(
              child: cover
                  // a picture of the game itself fills the tile
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24), bottom: Radius.circular(12)),
                      child: Image.asset(img(g.$4), fit: BoxFit.cover, width: double.infinity),
                    )
                  : Floaty(
                      amount: 2,
                      tilt: .03,
                      period: Duration(milliseconds: 2600 + 170 * i),
                      child: Image.asset(img(g.$4)),
                    ),
            ),
            SizedBox(
              height: isShort(context) ? 36 : 44,
              child: FitText(name, lines: 2, max: 19, min: 10, style: (z) => disp(z, w: FontWeight.w600, h: 1.15)),
            ),
          ],
        ),
      ),
    );
  }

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
              style: disp(24),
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
                      Text(x.$3, style: disp(18, w: FontWeight.w600)),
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
