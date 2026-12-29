import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/theme.dart';
import 'kid.dart';

/// The gear of the settings, the same drawing as ../public/img/n/ic-gear.svg.
class Gear extends StatelessWidget {
  const Gear({super.key, this.size = 36});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const _GearPainter());
}

class _GearPainter extends CustomPainter {
  const _GearPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    const c = Offset(32, 32);
    // eight teeth, each a little narrower at its end
    final teeth = <Offset>[
      for (var i = 0; i < 8; i++)
        for (final (a, r) in const [(-.371, 21.0), (-.203, 28.5), (.203, 28.5), (.371, 21.0)]) c + Offset.fromDirection(i * pi / 4 + a, r),
    ];
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addPolygon(teeth, true)
      ..addOval(Rect.fromCircle(center: c, radius: 10));
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8FB4DA), Color(0xFF3E6E9E)],
        ).createShader(const Rect.fromLTWH(0, 0, 64, 64)),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      path,
      line
        ..strokeWidth = 2.4
        ..color = const Color(0xFF2D557E),
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: 18),
      pi + .4,
      .9,
      false,
      line
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: .65),
    );
  }

  @override
  bool shouldRepaint(_GearPainter old) => false;
}

/// The door to the settings: the gear and its word.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = App.of(context).t;
    return Press(
      label: t('الإعدادات', 'Settings'),
      onTap: onTap,
      child: Container(
        width: 70,
        height: 56,
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: ink.withValues(alpha: .14), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            const Gear(size: 30),
            Expanded(
              child: FittedBox(child: Text(t('الإعدادات', 'Settings'), style: disp(15, h: 1.25))),
            ),
          ],
        ),
      ),
    );
  }
}
