import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/content.dart';
import '../core/theme.dart';
import 'fit.dart';
import 'kid.dart';

/// Leaving a screen stops its sound at once, not after the screen is gone: the lesson below starts to recite again.
class QuietExit extends StatelessWidget {
  const QuietExit({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (did, _) {
      if (did) App.read(context).sound.stop();
    },
    child: child,
  );
}

/// A small window over the page, for a few words and buttons. Everything in it is seen at once.
Future<T?> showCard<T>(BuildContext context, WidgetBuilder body) => showDialog<T>(
  context: context,
  barrierColor: ink.withValues(alpha: .55),
  builder: (c) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(14),
    child: Column560(
      max: 440,
      child: Panel(
        edge: App.of(c).world.acc,
        child: Builder(builder: body),
      ),
    ),
  ),
);

/// The numbers of the ayahs. A touch goes to that ayah; a long surah shows a part of them, with arrows.
class AyahNumbers extends StatefulWidget {
  const AyahNumbers({super.key, required this.count, required this.at, required this.done, required this.onTap, this.size = 38});
  final int count, at, done;
  final double size;
  final ValueChanged<int> onTap;
  @override
  State<AyahNumbers> createState() => _AyahNumbersState();
}

class _AyahNumbersState extends State<AyahNumbers> {
  int? _page;

  @override
  void didUpdateWidget(AyahNumbers old) {
    super.didUpdateWidget(old);
    if (old.at != widget.at) _page = null;
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), d = widget.size, n = widget.count;
    Widget ball(int i) {
      final now = i == widget.at, done = i < widget.done && !now;
      return Press(
        label: app.t('الآية ${app.store.num(i + 1)}', 'Ayah ${i + 1}'),
        onTap: () => widget.onTap(i),
        child: AnimatedContainer(
          key: ValueKey('ayah$i'),
          duration: const Duration(milliseconds: 220),
          width: d,
          height: d,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: now
                ? const Color(0xFFFFC83D)
                : done
                ? good
                : Colors.white.withValues(alpha: .85),
            border: Border.all(color: now ? app.world.pri : Colors.white, width: now ? 3 : 2),
          ),
          child: Text(app.store.num(i + 1), style: disp(d * .45, color: done ? goodInk : ink, h: 1.2)),
        ),
      );
    }

    return SizedBox(
      height: d,
      child: LayoutBuilder(
        builder: (_, box) {
          const gap = 6.0;
          final all = ((box.maxWidth + gap) / (d + gap)).floor();
          if (n <= all) return Row(mainAxisAlignment: MainAxisAlignment.center, spacing: gap, children: [for (var i = 0; i < n; i++) ball(i)]);
          final per = all - 2, pages = (n / per).ceil(), page = (_page ?? widget.at ~/ per).clamp(0, pages - 1);
          Widget arrow(bool next) {
            final to = page + (next ? 1 : -1), on = to >= 0 && to < pages;
            return Visibility(
              visible: on,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Press(
                label: next ? app.t('أرقام أخرى', 'More numbers') : app.t('الأرقام السابقة', 'Numbers before'),
                onTap: on ? () => setState(() => _page = to) : null,
                child: SizedBox(
                  width: d,
                  height: d,
                  child: Padding(
                    padding: EdgeInsets.all(d * .1),
                    child: Transform.flip(flipX: next != app.store.isAr, child: Image.asset(img('r/ui-back'))),
                  ),
                ),
              ),
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: gap,
            children: [
              arrow(false),
              for (var i = page * per; i < (page + 1) * per; i++) i < n ? ball(i) : SizedBox(width: d),
              arrow(true),
            ],
          );
        },
      ),
    );
  }
}

/// A picture with its word under it, or beside it when it is [wide].
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.picture,
    required this.text,
    required this.onTap,
    this.height = 60,
    this.wide = false,
    this.flip = false,
    this.color = Colors.white,
  });
  final String picture, text;
  final VoidCallback? onTap;
  final double height;
  final bool wide, flip;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final pic = Transform.flip(flipX: flip, child: Image.asset(img(picture)));
    return Press(
      label: text,
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? .4 : 1,
        child: Container(
          height: height,
          padding: wide ? const EdgeInsets.symmetric(horizontal: 6, vertical: 5) : const EdgeInsets.fromLTRB(3, 4, 3, 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height * .3),
            boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: wide
              ? Row(
                  children: [
                    Flexible(
                      flex: 2,
                      child: SizedBox(width: height * .66, height: height * .66, child: pic),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      flex: 3,
                      child: FitText(text, lines: text.contains(' ') ? 2 : 1, max: height * .34, min: 9, style: (z) => disp(z, h: 1.2)),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Expanded(flex: 5, child: pic),
                    Expanded(
                      flex: 4,
                      child: FitText(
                        text,
                        lines: 2,
                        max: height * .23,
                        min: 8,
                        style: (z) => disp(z, w: FontWeight.w600, h: 1.1),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Which part of the surah: this ayah, from the first ayah to here, or all of it. [from] and [to] count from 0, both included.
class PartChips extends StatelessWidget {
  const PartChips({super.key, required this.surah, required this.ay, required this.from, required this.to, required this.onPick});
  final Surah surah;
  final int ay, from, to;
  final void Function(int from, int to) onPick;

  /// The ayah that the child is at in this surah.
  static int here(App app, Surah s) => app.store.memorized(s.id) ? s.verses.length - 1 : app.store.ayahOf(s.id).clamp(0, s.verses.length - 1);

  @override
  Widget build(BuildContext context) {
    final app = App.of(context), t = app.t, n = surah.verses.length, x = app.store.num(ay + 1), short = isShort(context);
    final parts = [
      (ay, ay, t('آية $x', 'Ayah $x')),
      if (ay > 0 && ay < n - 1) (0, ay, t('من 1 إلى $x', '1 to $x')),
      if (n > 1) (0, n - 1, t('السورة كاملة', 'Whole surah')),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          for (final p in parts)
            Flexible(
              flex: p.$2 > p.$1 ? 5 : 3,
              child: Press(
                label: p.$3,
                onTap: () => onPick(p.$1, p.$2),
                child: Container(
                  height: short ? 38 : 46,
                  constraints: const BoxConstraints(maxWidth: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: p.$1 == from && p.$2 == to ? const Color(0xFFFFC83D) : Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: p.$1 == from && p.$2 == to ? app.world.pri : Colors.white, width: 3),
                  ),
                  child: FitText(p.$3, lines: 1, max: 18, min: 9, style: (z) => disp(z, h: 1.2)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "I finished today's portion", with how many ayahs were learned in the lessons today.
class PortionButton extends StatelessWidget {
  const PortionButton({super.key, required this.onTap, this.height = 56});
  final VoidCallback onTap;
  final double height;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), s = app.store, text = app.t('أنجزت حفظ ورد اليوم', 'I finished today\'s portion'), c = app.world.pri;
    final done = s.of(s.ayahsToday.clamp(0, s.goal), s.goal);
    return Pulse(
      on: s.portionDone,
      child: Press(
        label: '$text، $done',
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height * .38),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, .9, .9, 1],
              colors: [Color.lerp(c, Colors.white, .14)!, c, Color.lerp(c, Colors.black, .28)!, Color.lerp(c, Colors.black, .28)!],
            ),
          ),
          child: Row(
            children: [
              Image.asset(img('r/ui-check'), width: height * .56),
              const SizedBox(width: 6),
              Expanded(
                child: FitText(
                  text,
                  lines: 1,
                  max: height * .38,
                  min: 11,
                  style: (z) => disp(z, color: Colors.white, h: 1.25),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .22), borderRadius: BorderRadius.circular(99)),
                child: Text(done, style: disp(height * .29, color: Colors.white, h: 1.25)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
