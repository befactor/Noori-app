import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/fit.dart';
import '../widgets/kid.dart';

/// The pictures a child earns, in the order they come: one for each surah and one for each day's portion.
const stickerPictures = [
  'r/sk-star', 'r/dy-rab', 'r/dy-lantern', 'r/sk-butterfly', 'g/panda', 'r/ho-flower', 'r/sk-sun', 'r/ui-funk', 'g/strawberry', 'r/dy-crescent', //
  'r/dy-teddy', 'g/balloon', 'r/sk-moon', 'g/cat', 'r/ho-cake', 'r/dy-house', 'r/ho-star', 'r/sk-heart', 'g/cone', 'r/dy-plant', //
  'r/ho-jelly', 'r/dy-dates', 'r/sk-flower', 'r/ui-gift', 'g/grapes', 'r/ho-ring', 'r/dy-pot', 'r/ui-medal', 'r/ho-heart', 'r/dy-rab-joy', //
];

/// The sticker book: earned stickers wait below the page, and the child puts each one where it should be.
class StickersScreen extends StatefulWidget {
  const StickersScreen({super.key});
  static const perPage = 10;
  @override
  State<StickersScreen> createState() => _StickersState();
}

class _StickersState extends State<StickersScreen> {
  late final App _app = App.read(context);
  final _page = GlobalKey();
  late final int _pages = (_app.store.stickers / StickersScreen.perPage).ceil().clamp(1, 99);
  late int _at = _pages - 1;

  Offset? _part(Offset global) {
    final box = _page.currentContext!.findRenderObject()! as RenderBox, p = box.globalToLocal(global), z = box.size;
    return (Offset.zero & z).contains(p) ? Offset(p.dx / z.width, p.dy / z.height) : null;
  }

  void _put(int n, Offset p) {
    final first = _app.store.stickerAt(n) == null;
    _app.store.placeSticker(n, p.dx.clamp(.1, .9), p.dy.clamp(.1, .9));
    _app.sound.fx(first ? Fx.ok : Fx.tap);
    setState(() {});
  }

  /// A free place for a sticker that is only touched.
  Offset _free(int k) => Offset(.18 + (k % 3) * .32, .16 + (k ~/ 3) * .23 + (k == 9 ? -.02 : 0));

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, s = app.store, short = isShort(context), from = _at * StickersScreen.perPage;
    final here = [for (var n = from; n < from + StickersScreen.perPage && n < s.stickers; n++) n];
    final wait = here.where((n) => s.stickerAt(n) == null).toList();
    Widget pic(int n, double size) => Image.asset(img(stickerPictures[n % stickerPictures.length]), width: size, height: size);
    return Scaffold(
      body: Sky(
        child: SafeArea(
          child: Column560(
            max: 700,
            child: Column(
              children: [
                TopBar(title: t('ملصقاتي', 'My stickers')),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: DragTarget<int>(
                      onAcceptWithDetails: (d) {
                        final p = _part(d.offset + const Offset(38, 38));
                        if (p != null) _put(d.data, p);
                      },
                      builder: (_, over, _) => Container(
                        key: _page,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: over.isEmpty ? Colors.white : good, width: 6),
                          image: DecorationImage(image: AssetImage(img(const ['n/bg-home', 'mapbg', 'r/hb-read-bg'][_at % 3])), fit: BoxFit.cover),
                        ),
                        child: LayoutBuilder(
                          builder: (_, c) {
                            final z = c.biggest, k = (z.shortestSide * .25).clamp(56.0, 150.0);
                            return Stack(
                              children: [
                                if (s.stickers == 0)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(22),
                                      child: Panel(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Floaty(child: _First()),
                                            Text(
                                              t(
                                                s.bg('احفظ وردك لتربح أول ملصق', 'احفظي وردك لتربحي أول ملصق'),
                                                'Finish today\'s portion to win your first sticker',
                                              ),
                                              textAlign: TextAlign.center,
                                              style: disp(22, w: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                for (final n in here)
                                  if (s.stickerAt(n) case final (double, double) p)
                                    Positioned(
                                      left: p.$1 * z.width - k / 2,
                                      top: p.$2 * z.height - k / 2,
                                      child: Semantics(
                                        label: t('ملصق ${s.num(n + 1)}', 'Sticker ${n + 1}'),
                                        child: GestureDetector(
                                          onPanUpdate: (d) => _move(n, p, d.delta, z),
                                          onTap: () => app.sound.fx(Fx.chirp),
                                          child: Transform.rotate(
                                            angle: (n % 5 - 2) * .06,
                                            child: _Cut(child: pic(n, k)),
                                          ),
                                        ),
                                      ),
                                    ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: short ? 84 : 108,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Row(
                      children: [
                        if (_pages > 1) Arrow(next: false, size: 48, onTap: _at > 0 ? () => setState(() => _at--) : null),
                        Expanded(
                          child: s.stickers == 0
                              ? const SizedBox()
                              : wait.isEmpty
                              ? Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(img('r/ui-star'), width: 40),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: FitText(
                                          t('${s.num(s.stickers)} من الملصقات', '${s.stickers} stickers'),
                                          lines: 1,
                                          max: 24,
                                          min: 10,
                                          style: (z) => disp(z, w: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (final n in wait.take(4))
                                      Flexible(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 3),
                                          child: Draggable<int>(
                                            data: n,
                                            maxSimultaneousDrags: 1,
                                            dragAnchorStrategy: (_, _, _) => const Offset(38, 38),
                                            feedback: _Cut(child: pic(n, 76)),
                                            childWhenDragging: const SizedBox(width: 76),
                                            child: Press(
                                              label: t('ملصق جديد ${s.num(n + 1)}', 'New sticker ${n + 1}'),
                                              onTap: () => _put(n, _free(n - from)),
                                              child: Pulse(
                                                on: n == wait.first,
                                                child: _Cut(child: pic(n, 76)),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                        if (_pages > 1) Arrow(next: true, size: 48, onTap: _at < _pages - 1 ? () => setState(() => _at++) : null),
                      ],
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

  void _move(int n, (double, double) p, Offset d, Size z) {
    _app.store.placeSticker(n, (p.$1 + d.dx / z.width).clamp(.1, .9), (p.$2 + d.dy / z.height).clamp(.1, .9));
    setState(() {});
  }
}

class _First extends StatelessWidget {
  const _First();
  @override
  Widget build(BuildContext context) => Image.asset(img(stickerPictures.first), width: 110);
}

/// The white rim of a sticker.
class _Cut extends StatelessWidget {
  const _Cut({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .92),
      borderRadius: BorderRadius.circular(26),
      boxShadow: [BoxShadow(color: ink.withValues(alpha: .18), blurRadius: 8, offset: const Offset(0, 3))],
    ),
    child: child,
  );
}
