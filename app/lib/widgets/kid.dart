import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/sound.dart';
import '../core/theme.dart';

/// Anything a child can touch: it sinks under the finger, answers with a sound and a small vibration.
class Press extends StatefulWidget {
  const Press({super.key, required this.onTap, required this.child, this.label, this.fx = Fx.tap});
  final VoidCallback? onTap;
  final Widget child;
  final String? label;
  final Fx fx;
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              App.read(context).sound.fx(widget.fx);
              HapticFeedback.lightImpact();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? .92 : 1,
        duration: Duration(milliseconds: _down ? 60 : 260),
        curve: _down ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    ),
  );
}

/// The one main action of a screen: large, with a picture and a thick lower edge.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.text,
    required this.onTap,
    this.picture,
    this.sub,
    this.color,
    this.textColor,
    this.height = 78,
    this.wide = true,
    this.below,
  });

  /// Something small under the words, like the rounds that were said.
  final Widget? below;
  final String text;
  final String? sub, picture;
  final VoidCallback? onTap;
  final Color? color, textColor;
  final double height;

  /// Fills the width it is given.
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final soft = color != null && color!.computeLuminance() > .7, f = textColor ?? (color == null || soft ? ink : Colors.white), off = onTap == null;
    final top = color == null ? const Color(0xFFFFE885) : (soft ? Colors.white : Color.lerp(color, Colors.white, .18)!),
        low = color == null ? sun : (soft ? const Color(0xFFFFF3D6) : color!);
    return Press(
      onTap: onTap,
      label: sub == null ? text : '$text، $sub',
      fx: Fx.pop,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: off ? .45 : 1,
        child: Container(
          width: wide ? double.infinity : null,
          constraints: BoxConstraints(minHeight: height),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height * .38),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, low]),
            border: Border.all(color: soft ? goldLine : const Color(0xFFFFF5AA), width: 3),
            boxShadow: [
              const BoxShadow(color: Color(0x55341432), blurRadius: 14, offset: Offset(0, 11)),
              BoxShadow(color: color == null || soft ? const Color(0xFFBA682C) : Color.lerp(color, Colors.black, .35)!, offset: Offset(0, soft ? 4 : 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (picture != null) ...[Image.asset(img(picture!), width: height * .66, height: height * .66), const SizedBox(width: 10)],
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(text, maxLines: 1, style: disp(height * .32, color: f, h: 1.25)),
                    ),
                    if (sub != null)
                      Text(
                        sub!,
                        textAlign: TextAlign.center,
                        style: txt(14, color: f, h: 1.3),
                      ),
                    ?below,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round picture button (back, pause, listen again).
class RoundPic extends StatelessWidget {
  const RoundPic({super.key, required this.picture, required this.label, required this.onTap, this.size = 56, this.showLabel = false, this.flip = false});
  final String picture, label;
  final VoidCallback? onTap;
  final double size;
  final bool showLabel, flip;
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    label: label,
    child: Opacity(
      opacity: onTap == null ? .4 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(size * .13),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: paper,
              border: Border.all(color: goldLine, width: 2),
              boxShadow: const [BoxShadow(color: Color(0xFF884139), offset: Offset(0, 3.5))],
            ),
            child: Transform.flip(flipX: flip, child: Image.asset(img(picture))),
          ),
          if (showLabel)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(label, style: white(14, w: FontWeight.w600, h: 1.2)),
            ),
        ],
      ),
    ),
  );
}

/// White rounded panel.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = const Color(0xFFFFFCF3), this.edge, this.radius = 28});
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color? edge;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(color: Color(0x44301C54), blurRadius: 16, offset: Offset(0, 10)),
        BoxShadow(color: Color(0xFFC57146), offset: Offset(0, 4)),
      ],
    ),
    // drawn over the padding, so that the edge takes no room from the words
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: edge ?? goldLine, width: 3),
    ),
    child: child,
  );
}

/// Small slow up-and-down motion, so the characters look alive.
class Floaty extends StatefulWidget {
  const Floaty({super.key, required this.child, this.amount = 6, this.tilt = .02, this.period = const Duration(milliseconds: 2800), this.scale = 0});
  final Widget child;
  final double amount, tilt, scale;
  final Duration period;
  @override
  State<Floaty> createState() => _FloatyState();
}

class _FloatyState extends State<Floaty> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.period);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (_, child) {
      final s = sin(_c.value * 2 * pi);
      return Transform.translate(
        offset: Offset(0, -widget.amount * s),
        child: Transform.rotate(
          angle: widget.tilt * sin(_c.value * 2 * pi + 1),
          alignment: Alignment.bottomCenter,
          child: widget.scale == 0 ? child : Transform.scale(scale: 1 + widget.scale * (s + 1) / 2, child: child),
        ),
      );
    },
  );
}

/// The child's character. A touch makes it jump.
class Hero3 extends StatefulWidget {
  const Hero3({super.key, required this.look, required this.height, this.onTap});
  final String look;
  final double height;
  final VoidCallback? onTap;
  @override
  State<Hero3> createState() => Hero3State();
}

class Hero3State extends State<Hero3> with SingleTickerProviderStateMixin {
  late final _j = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  void jump() => _j.forward(from: 0);
  @override
  void dispose() {
    _j.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Press(
    label: App.of(context).t('شخصيتي', 'My character'),
    fx: Fx.pop,
    onTap: () {
      jump();
      widget.onTap?.call();
    },
    child: Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: widget.height * .42,
          height: widget.height * .07,
          decoration: BoxDecoration(color: ink.withValues(alpha: .13), borderRadius: BorderRadius.all(Radius.elliptical(widget.height, widget.height * .16))),
        ),
        AnimatedBuilder(
          animation: _j,
          builder: (_, child) {
            final v = _j.value, up = sin(v * pi), squash = v == 0 || v == 1 ? 0.0 : .06 * cos(v * 2 * pi);
            return Transform.translate(
              offset: Offset(0, -widget.height * .16 * up),
              child: Transform.scale(alignment: Alignment.bottomCenter, scaleX: 1 + squash, scaleY: 1 - squash, child: child),
            );
          },
          child: Floaty(
            amount: 2,
            tilt: .012,
            scale: .012,
            child: Image.asset(img('r/ch-${widget.look}'), height: widget.height, fit: BoxFit.contain),
          ),
        ),
      ],
    ),
  );
}

/// The teacher with her words in a bubble. A touch makes her say them.
class TeacherSays extends StatelessWidget {
  const TeacherSays({super.key, required this.text, required this.onTap, this.pose = 'wave', this.size = 92});
  final String text, pose;
  final VoidCallback onTap;
  final double size;
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    label: text,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          transitionBuilder: (c, a) => ScaleTransition(
            scale: Tween(begin: .85, end: 1.0).animate(a),
            alignment: Alignment.bottomCenter,
            child: FadeTransition(opacity: a, child: c),
          ),
          child: Image.asset(img('r/tch-$pose'), key: ValueKey(pose), width: size, height: size),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(22),
                topEnd: Radius.circular(22),
                bottomEnd: Radius.circular(22),
                bottomStart: Radius.circular(4),
              ),
              boxShadow: [BoxShadow(color: ink.withValues(alpha: .10), blurRadius: 14, offset: const Offset(0, 5))],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                text,
                key: ValueKey(text),
                style: disp(19, w: FontWeight.w600, h: 1.35),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Up to three stars, filled as they are won.
class Stars extends StatelessWidget {
  const Stars(this.n, {super.key, this.size = 18, this.pop = false});
  final int n;
  final double size;
  final bool pop;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 3; i++)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size * .04),
          child: _star(i),
        ),
    ],
  );
  Widget _star(int i) {
    final on = i < n;
    final s = ColorFiltered(
      colorFilter: on ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.mode(Color(0xFFD5DEE6), BlendMode.srcIn),
      child: Image.asset(img('r/ui-star'), width: size, height: size),
    );
    if (!pop || !on) return s;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + 280 * i),
      curve: Interval(.28 * i / (.5 + .28 * i), 1, curve: Curves.elasticOut),
      builder: (_, v, c) => Transform.scale(scale: v, child: c),
      child: s,
    );
  }
}

/// Falling paper pieces for a happy moment. Draws nothing after it ends.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.count = 70});
  final int count;
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => CustomPaint(size: Size.infinite, painter: _Paper(_c.value, widget.count)),
    ),
  );
}

class _Paper extends CustomPainter {
  _Paper(this.v, this.n);
  final double v;
  final int n;
  static const _colors = [Color(0xFFFFC23D), Color(0xFF5FD6B5), Color(0xFFFF8FB8), Color(0xFF7FB8FF), Color(0xFFC89BFF), Color(0xFFFF8A73)];
  @override
  void paint(Canvas canvas, Size size) {
    if (v >= 1) return;
    final r = Random(7), p = Paint();
    for (var i = 0; i < n; i++) {
      final x0 = r.nextDouble(), dx = r.nextDouble() * .3 - .15, delay = r.nextDouble() * .25, speed = .9 + r.nextDouble() * .7, turn = r.nextDouble() * 9;
      final u = ((v - delay) * speed / .75).clamp(0.0, 1.2);
      if (u <= 0) continue;
      canvas.save();
      canvas.translate((x0 + dx * u + .02 * sin(u * 12 + i)) * size.width, (-.05 + 1.15 * u) * size.height);
      canvas.rotate(turn * u);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -8, 12, 16), const Radius.circular(3)), p..color = _colors[i % 6]);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Paper old) => old.v != v;
}

/// The painted place behind a screen. Each world has its own; a screen may name another with [place].
class Sky extends StatelessWidget {
  const Sky({super.key, required this.child, this.scene = false, this.place});
  final Widget child;
  final String? place;

  /// The place itself, without the indigo veil that keeps a title readable.
  final bool scene;
  static const _of = {'noor': 'sc-mosque', 'space': 'sc-space', 'football': 'br-pitch', 'garden': 'sc-farm', 'beads': 'sc-sea'};
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: indigo,
      image: DecorationImage(image: AssetImage(img('r/${place ?? _of[App.of(context).world.key] ?? 'sc-mosque'}')), fit: BoxFit.cover),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .22, .6, 1],
          colors: [
            indigo.withValues(alpha: scene ? .35 : .8),
            indigo.withValues(alpha: scene ? 0 : .3),
            indigo.withValues(alpha: scene ? 0 : .18),
            indigo.withValues(alpha: scene ? .1 : .45),
          ],
        ),
      ),
      child: child,
    ),
  );
}

/// Short phones get smaller helpers, so the main thing keeps its room.
bool isShort(BuildContext c) => MediaQuery.sizeOf(c).height < 680;

/// Keeps phone proportions on tablets.
class Column560 extends StatelessWidget {
  const Column560({super.key, required this.child, this.max = 620});
  final Widget child;
  final double max;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: child,
    ),
  );
}

Route<T> rise<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 240),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, a, _, c) {
    final v = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: v,
      child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(v), child: c),
    );
  },
);

/// Small stars that shine and fade behind the character.
class Twinkles extends StatefulWidget {
  const Twinkles({super.key, this.count = 14});
  final int count;
  @override
  State<Twinkles> createState() => _TwinklesState();
}

class _TwinklesState extends State<Twinkles> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _Shine(_c, widget.count))),
  );
}

class _Shine extends CustomPainter {
  _Shine(this.a, this.n) : super(repaint: a);
  final Animation<double> a;
  final int n;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(11);
    for (var i = 0; i < n; i++) {
      final x = r.nextDouble() * size.width, y = r.nextDouble() * size.height * .9, k = 5 + r.nextDouble() * 8, shift = r.nextDouble();
      final v = sin(((a.value * (2 + i % 3) + shift) % 1) * pi), s = k * v;
      if (s < .5) continue;
      final p = Path()
        ..moveTo(x, y - s)
        ..quadraticBezierTo(x, y, x + s, y)
        ..quadraticBezierTo(x, y, x, y + s)
        ..quadraticBezierTo(x, y, x - s, y)
        ..quadraticBezierTo(x, y, x, y - s);
      canvas.drawPath(p, Paint()..color = (i.isEven ? const Color(0xFFFFE28A) : Colors.white).withValues(alpha: .9 * v));
    }
  }

  @override
  bool shouldRepaint(_Shine old) => false;
}
