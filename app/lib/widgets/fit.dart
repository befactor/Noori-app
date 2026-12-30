import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/sound.dart';
import '../core/theme.dart';
import 'kid.dart';

/// Text in the largest size that shows all of it in the room it gets. A child never has to scroll to
/// read; only if even [min] is too large does the text scroll.
class FitText extends StatelessWidget {
  const FitText(
    this.text, {
    super.key,
    required this.style,
    required this.max,
    this.min = 15,
    this.dir,
    this.lines,
    this.hug = false,
    this.spans,
    this.reverse = false,
  });
  final String text;
  final TextStyle Function(double size) style;
  final double max, min;
  final TextDirection? dir;
  final int? lines;

  /// Takes only the height of the text.
  final bool hug;

  /// The same text in pieces with their own colours.
  final List<InlineSpan>? spans;

  /// When it has to scroll, the end is shown first.
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    final d = dir ?? Directionality.of(context), scaler = MediaQuery.textScalerOf(context), base = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (_, box) {
        bool fits(double s) {
          final p = TextPainter(
            text: TextSpan(text: spans == null ? text : null, children: spans, style: base.merge(style(s))),
            textDirection: d,
            textAlign: TextAlign.center,
            textScaler: scaler,
            maxLines: lines,
          )..layout();
          // measured before wrapping: afterwards a broken word would count as short
          final word = p.minIntrinsicWidth;
          p.layout(maxWidth: box.maxWidth);
          final ok = p.height <= box.maxHeight && (lines == 1 ? p.maxIntrinsicWidth : word) <= box.maxWidth && !p.didExceedMaxLines;
          p.dispose();
          return ok;
        }

        var lo = min, hi = max;
        if (fits(hi)) {
          lo = hi;
        } else {
          while (hi - lo > .5) {
            final m = (lo + hi) / 2;
            fits(m) ? lo = m : hi = m;
          }
        }
        final t = Text.rich(
          TextSpan(text: spans == null ? text : null, children: spans),
          textDirection: d,
          textAlign: TextAlign.center,
          maxLines: lines,
          style: style(lo),
        );
        return Center(
          heightFactor: hug ? 1 : null,
          child: lo > min || fits(min) ? t : SingleChildScrollView(reverse: reverse, child: t),
        );
      },
    );
  }
}

/// Back, the name of the place, and one thing at the other end.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, this.end, this.onBack, this.sub, this.onTitle});
  final String title;
  final Widget? end;

  /// A small line under the title.
  final Widget? sub;
  final VoidCallback? onTitle;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context), short = isShort(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(12, short ? 6 : 10, 12, 4),
      child: Row(
        children: [
          RoundPic(
            picture: 'r/ui-back',
            flip: app.store.isAr,
            size: short ? 48 : 56,
            label: app.t('رجوع', 'Back'),
            onTap: onBack ?? () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onTitle,
              child: SizedBox(
                height: short ? 44 : 54,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      flex: 3,
                      child: SizedBox(
                        height: sub == null ? (short ? 40 : 48) : null,
                        child: FitText(title, lines: sub == null ? 2 : 1, max: short ? 24 : 27, min: 11, style: (s) => white(s, h: 1.2)),
                      ),
                    ),
                    if (sub != null)
                      Flexible(
                        flex: 2,
                        child: FittedBox(fit: BoxFit.scaleDown, child: sub),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          end ?? SizedBox(width: short ? 48 : 56),
        ],
      ),
    );
  }
}

/// A large arrow to the next or the previous page.
class Arrow extends StatelessWidget {
  const Arrow({super.key, required this.next, required this.onTap, this.size = 64, this.label});
  final String? label;
  final bool next;
  final VoidCallback? onTap;
  final double size;
  @override
  Widget build(BuildContext context) {
    final app = App.of(context);
    return RoundPic(
      picture: 'r/ui-back',
      flip: next != app.store.isAr,
      size: size,
      label: label ?? (next ? app.t('التالي', 'Next') : app.t('السابق', 'Previous')),
      onTap: onTap,
    );
  }
}

/// Where the child is among the pages.
class Dots extends StatelessWidget {
  const Dots(this.count, this.at, {super.key});
  final int count, at;
  @override
  Widget build(BuildContext context) => count > 7
      ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .9), borderRadius: BorderRadius.circular(99)),
          child: Text(App.of(context).store.of(at + 1, count), style: disp(20, h: 1.3)),
        )
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: i == at ? 24 : 11,
                height: 11,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: i == at ? sun : Colors.white.withValues(alpha: .75), borderRadius: BorderRadius.circular(9)),
              ),
          ],
        );
}

/// Many pictures without scrolling: as many as fit are shown, the rest are behind big arrows.
class Pages extends StatefulWidget {
  const Pages({
    super.key,
    required this.count,
    required this.item,
    required this.tile,
    this.first = 0,
    this.gap = 10,
    this.maxCols = 6,
    this.slim = false,
    this.tall = 9,
  });
  final int count, first, maxCols;
  final double gap;

  /// Smaller arrows, where the room is short.
  final bool slim;

  /// The greatest height of one picture for its width.
  final double tall;

  /// The smallest size of one picture.
  final Size tile;
  final Widget Function(BuildContext, int) item;
  @override
  State<Pages> createState() => _PagesState();
}

class _PagesState extends State<Pages> {
  PageController? _c;
  int _at = 0, _per = 0;

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _go(int d) => _c!.animateToPage(_at + d, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final g = widget.gap, w = box.maxWidth - 2 * g;
      final cols = ((w + g) / (widget.tile.width + g)).floor().clamp(1, min<int>(widget.maxCols, max<int>(1, widget.count)));
      int rowsIn(double h) => ((h - g) / (widget.tile.height + g)).floor().clamp(1, 9);
      final one = rowsIn(box.maxHeight) * cols >= widget.count;
      final bar = one
          ? 0.0
          : widget.slim
          ? 46.0
          : (isShort(context) ? 56.0 : 72.0);
      final rows = one ? (widget.count / cols).ceil() : rowsIn(box.maxHeight - bar), per = rows * cols;
      final pages = (widget.count / per).ceil();
      if (per != _per) {
        // the room changed: stay with the same picture
        final keep = _per == 0 ? widget.first : _at * _per;
        _per = per;
        _at = (keep ~/ per).clamp(0, pages - 1);
        _c?.dispose();
        _c = PageController(initialPage: _at);
      }
      return Column(
        children: [
          Expanded(
            child: PageView.builder(
              key: ValueKey(per),
              controller: _c,
              itemCount: pages,
              onPageChanged: (p) => setState(() => _at = p),
              itemBuilder: (c, p) => Padding(
                padding: EdgeInsets.fromLTRB(g, g / 2, g, g / 2),
                child: LayoutBuilder(
                  builder: (_, c2) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var r = 0; r < rows; r++)
                        SizedBox(
                          height: min((c2.maxHeight / rows).floorToDouble(), w / cols * widget.tall),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var k = 0; k < cols; k++)
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.all(g / 2),
                                    child: p * per + r * cols + k < widget.count ? widget.item(c, p * per + r * cols + k) : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!one)
            SizedBox(
              height: bar,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Arrow(next: false, size: bar - 10, onTap: _at > 0 ? () => _go(-1) : null),
                  const SizedBox(width: 18),
                  Dots(pages, _at),
                  const SizedBox(width: 18),
                  Arrow(next: true, size: bar - 10, onTap: _at < pages - 1 ? () => _go(1) : null),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// The happy end of anything a child finishes.
class WinView extends StatefulWidget {
  const WinView({
    super.key,
    required this.title,
    this.sub,
    required this.button,
    required this.onTap,
    this.picture = 'n/badge-trophy',
    this.buttonPicture = 'r/ui-play',
    this.lines = const ['ما شاء الله'],
    this.onBack,
    this.stars,
  });

  /// One to three stars that were won.
  final int? stars;
  final String title, button, picture, buttonPicture;
  final String? sub;
  final VoidCallback onTap;

  /// A way back, when the button does something else.
  final VoidCallback? onBack;
  final List<String> lines;
  @override
  State<WinView> createState() => _WinViewState();
}

class _WinViewState extends State<WinView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      App.read(context).sound.fx(Fx.clap);
      App.read(context).teacher.say(widget.lines);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = App.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (widget.onBack != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RoundPic(
                    picture: 'r/ui-back',
                    flip: app.store.isAr,
                    label: app.t('رجوع', 'Back'),
                    size: isShort(context) ? 48 : 56,
                    onTap: widget.onBack,
                  ),
                ),
              SizedBox(
                height: isShort(context) ? 52 : 64,
                child: FitText(widget.title, max: 36, lines: 1, style: (s) => white(s)),
              ),
              if (widget.stars != null) Stars(widget.stars!, size: isShort(context) ? 54 : 72, pop: true),
              if (widget.sub != null)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .2),
                  child: FitText(
                    widget.sub!,
                    hug: true,
                    max: 23,
                    style: (s) => white(s, w: FontWeight.w600).copyWith(color: const Color(0xFFFFE9A6)),
                  ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, c) {
                    final h = (c.maxHeight * .9).clamp(60.0, c.maxWidth * .92);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Hero3(look: app.store.look, height: h, onTap: app.teacher.praise),
                        Floaty(
                          child: Image.asset(img(widget.picture), width: h * .4, height: h * .4),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              BigButton(text: widget.button, picture: widget.buttonPicture, onTap: widget.onTap, height: isShort(context) ? 66 : 82),
            ],
          ),
        ),
        const Confetti(),
      ],
    );
  }
}

/// A drawing with round corners that keeps its shape.
class Framed extends StatelessWidget {
  const Framed(this.picture, {super.key, this.ratio = 1.5});
  final String picture;
  final double ratio;
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: ratio,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFFFC85C), width: 4),
        boxShadow: const [BoxShadow(color: Color(0xFFA4543D), offset: Offset(0, 5))],
        image: DecorationImage(image: AssetImage(img(picture)), fit: BoxFit.cover),
      ),
    ),
  );
}

/// A picture with a name to open: a hadith or a story.
class Cover extends StatelessWidget {
  const Cover({super.key, required this.picture, required this.title, required this.onTap, this.done = false, this.number, this.big = false});
  final String picture, title;
  final bool big;
  final String? number;
  final bool done;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Press(
    label: title,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: goldLine, width: 2),
        boxShadow: const [BoxShadow(color: Color(0xFFA4543D), offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Image.asset(img(picture), fit: BoxFit.cover),
                ),
                if (number != null)
                  PositionedDirectional(
                    top: 5,
                    start: 5,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 32),
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(99)),
                      child: Text(number!, style: disp(17, h: 1.2)),
                    ),
                  ),
                if (done) PositionedDirectional(bottom: 4, end: 4, child: Image.asset(img('r/ui-check'), width: 34, height: 34)),
              ],
            ),
          ),
          SizedBox(
            height: big ? 46 : 34,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FitText(
                title,
                lines: 1,
                max: big ? 27 : 19,
                min: 11,
                style: (s) => disp(s, w: FontWeight.w600, h: 1.3),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Breathes slowly when it is time to press.
class Pulse extends StatelessWidget {
  const Pulse({super.key, required this.child, this.on = true});
  final Widget child;
  final bool on;
  @override
  Widget build(BuildContext context) => Floaty(amount: 0, tilt: 0, scale: on ? .035 : 0, period: const Duration(milliseconds: 1500), child: child);
}

/// Shakes its child each time [times] grows.
class Shake extends StatelessWidget {
  const Shake({super.key, required this.times, required this.child});
  final int times;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: times.toDouble()),
    duration: const Duration(milliseconds: 480),
    builder: (_, v, c) => Transform.translate(offset: Offset(9 * sin((v % 1) * 6 * pi), 0), child: c),
    child: child,
  );
}

/// A star that jumps when it is won.
class WinStar extends StatelessWidget {
  const WinStar({super.key, required this.on, this.size = 42});
  final bool on;
  final double size;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: AnimatedScale(
      scale: on ? 1.08 : .86,
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      child: ColorFiltered(
        colorFilter: on ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.mode(Color(0xCCFFFFFF), BlendMode.srcIn),
        child: Image.asset(img('r/ui-star'), width: size, height: size),
      ),
    ),
  );
}

/// One of two or three parts of a screen: a picture and a word.
class PicTab extends StatelessWidget {
  const PicTab({super.key, required this.picture, required this.text, required this.on, required this.onTap});
  final String picture, text;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Press(
    label: text,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: isShort(context) ? 56 : 68,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: on ? sun : indigo.withValues(alpha: .92), borderRadius: BorderRadius.circular(20)),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          children: [
            Image.asset(img(picture), width: (c.maxWidth * .32).clamp(20, isShort(context) ? 34 : 46)),
            const SizedBox(width: 6),
            Expanded(
              child: FitText(text, lines: 2, max: 21, min: 10, style: (s) => disp(s, color: on ? ink : Colors.white, h: 1.25)),
            ),
          ],
        ),
      ),
    ),
  );
}
