import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import 'fit.dart';
import 'kid.dart';
import 'pin.dart';

/// The four places of the app, always at the bottom of the main screens (dock4 on the web).
class Dock extends StatelessWidget {
  const Dock({super.key, required this.at, required this.onGo});
  final int at;
  final void Function(int) onGo;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t;
    return DockBar(
      at: at,
      onGo: onGo,
      locked: app.store.playOpen ? null : 3,
      items: [
        ('n/ic-home', t('اليوم', 'Today')),
        ('r/ui-bulb', t('أكتشف', 'Explore')),
        ('n/ic-stories', t('قصص', 'Stories')),
        ('n/ic-games', t('ألعب', 'Play')),
      ],
    );
  }
}

/// A paper bar at the bottom with a few places; the open one is raised.
class DockBar extends StatelessWidget {
  const DockBar({super.key, required this.items, required this.at, required this.onGo, this.locked});
  final List<(String, String)> items;
  final int at;
  final int? locked;
  final void Function(int) onGo;
  @override
  Widget build(BuildContext context) {
    final short = isShort(context);
    return Container(
      decoration: const BoxDecoration(
        color: paper,
        border: Border(top: BorderSide(color: sun, width: 4)),
      ),
      padding: EdgeInsets.fromLTRB(8, short ? 4 : 8, 8, (short ? 4 : 8) + MediaQuery.paddingOf(context).bottom),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Row(
            children: [
              for (final (i, x) in items.indexed)
                Expanded(
                  child: Press(
                    key: ValueKey('dock$i'),
                    label: x.$2,
                    onTap: i == at ? null : () => onGo(i),
                    child: Transform.translate(
                      offset: Offset(0, i == at ? -4 : 0),
                      child: Container(
                        height: short ? 58 : 72,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
                        decoration: i == at
                            ? BoxDecoration(
                                color: indigo,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [BoxShadow(color: Color(0xFF181448), offset: Offset(0, 4))],
                              )
                            : null,
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Image.asset(img(x.$1)),
                                  if (i == locked) PositionedDirectional(bottom: -2, end: -8, child: Image.asset(img('r/ui-lock'), width: 22, height: 22)),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: short ? 20 : 26,
                              child: FittedBox(
                                child: Text(x.$2, style: disp(18, color: i == at ? Colors.white : ink, h: 1.3)),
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
        ),
      ),
    );
  }
}

/// From the dock of the stories or the games: the parents' code first, then the home opens the place.
Future<void> goPlace(BuildContext context, int to) async {
  if (!await askParents(context) || !context.mounted) return;
  App.read(context).sound.stop();
  Navigator.popUntil(context, (r) => r.isFirst);
  wanted.value = to;
}

/// The place that the home opens next, asked for in the dock of another screen.
final wanted = ValueNotifier<int?>(null);

/// The lesser choices of a screen wait behind the light bulb: a sheet with large picture buttons (sheet4 on the web).
Future<void> moreSheet(BuildContext context, List<(String, String, VoidCallback)> items) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0x99201848),
  builder: (c) {
    final short = isShort(c);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column560(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Panel(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var r = 0; r < items.length; r += 2)
                      Row(
                        children: [
                          for (var i = r; i < r + 2; i++)
                            Expanded(
                              child: i >= items.length
                                  ? const SizedBox()
                                  : Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: SoftTile(
                                        picture: items[i].$1,
                                        text: items[i].$2,
                                        height: short ? 74 : 92,
                                        onTap: () {
                                          Navigator.pop(c);
                                          items[i].$3();
                                        },
                                      ),
                                    ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              BigButton(text: App.of(c).t('إغلاق', 'Close'), height: short ? 54 : 64, onTap: () => Navigator.pop(c)),
            ],
          ),
        ),
      ),
    );
  },
);

/// A white tile with a picture over a word.
class SoftTile extends StatelessWidget {
  const SoftTile({super.key, required this.picture, required this.text, required this.onTap, this.height = 92});
  final String picture, text;
  final double height;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Press(
    label: text,
    onTap: onTap,
    child: Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0DFB4), width: 2),
      ),
      child: Column(
        children: [
          Expanded(child: Image.asset(img(picture))),
          SizedBox(
            height: height * .36,
            child: FitText(text, lines: 2, max: 18, min: 11, style: (z) => disp(z, h: 1.2)),
          ),
        ],
      ),
    ),
  );
}

/// The light bulb at the end of the top bar.
class MoreBulb extends StatelessWidget {
  const MoreBulb(this.items, {super.key});
  final List<(String, String, VoidCallback)> items;
  @override
  Widget build(BuildContext context) => RoundPic(
    key: const ValueKey('more'),
    picture: 'r/ui-bulb',
    size: isShort(context) ? 48 : 56,
    label: App.of(context).t('خيارات', 'Options'),
    onTap: () => moreSheet(context, items),
  );
}

/// A few choices side by side in an indigo band (picks4 on the web).
class Picks extends StatelessWidget {
  const Picks({super.key, required this.items, required this.at, required this.onPick});
  final List<(String, String)> items;
  final int at;
  final void Function(int) onPick;
  @override
  Widget build(BuildContext context) {
    final short = isShort(context), wide = items.length < 3;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 2, 12, 4),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: indigo.withValues(alpha: .93), borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          for (final (i, x) in items.indexed)
            Expanded(
              child: Press(
                label: x.$2,
                onTap: i == at ? null : () => onPick(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: wide ? (short ? 44 : 52) : (short ? 56 : 68),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(color: i == at ? sun : Colors.transparent, borderRadius: BorderRadius.circular(17)),
                  child: Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      wide ? Image.asset(img(x.$1), width: short ? 30 : 38) : Expanded(child: Image.asset(img(x.$1))),
                      if (wide) const SizedBox(width: 6),
                      Flexible(
                        flex: wide ? 1 : 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(x.$2, maxLines: 1, style: disp(wide ? 19 : 17, color: i == at ? ink : Colors.white, h: 1.3)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
