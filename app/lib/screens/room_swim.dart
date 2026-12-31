import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/sound.dart';
import '../core/theme.dart';
import '../widgets/doll.dart';
import '../widgets/fit.dart';
import '../widgets/hand.dart';
import '../widgets/kid.dart';
import 'room_base.dart';

class SwimScreen extends StatefulWidget {
  const SwimScreen({super.key});
  @override
  State<SwimScreen> createState() => _SwimState();
}

/// The swimmer follows the finger: ten starfish are collected, and the jellyfish only makes the ring wobble.
class _SwimState extends PlayState<SwimScreen> with SingleTickerProviderStateMixin {
  late final Ticker _tick = createTicker(_step);
  double _last = 0, _wait = 0, _x = .5, _to = .5;
  int _got = 0, _came = 0, _bumps = 0;
  final _sea = <({double x, double y, bool star, bool met})>[];
  static const _need = 10, _swimmer = .78;

  @override
  String get id => 'swim';
  @override
  String? get line => 'swim';
  @override
  String get title => t('السباحة', 'Swimming');
  @override
  void init() {
    _got = _came = 0;
    _sea.clear();
    _x = _to = .5;
    _wait = .3;
    if (!_tick.isActive) _tick.start();
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  void _step(Duration d) {
    final now = d.inMicroseconds / 1e6, dt = min(.05, max(0.0, now - _last));
    _last = now;
    if (over || !mounted || _got >= _need) return;
    setState(() {
      _x += (_to - _x) * min(1, dt * 14);
      _wait -= dt;
      if (_wait <= 0) {
        _wait = 1.05;
        _sea.add((x: .14 + r.nextDouble() * .72, y: -.1, star: _came++ < 3 || r.nextDouble() < .76, met: false));
      }
      for (var i = _sea.length - 1; i >= 0; i--) {
        final a = _sea[i], y = a.y + dt * .21;
        if (y > 1.1) {
          _sea.removeAt(i);
        } else if (!a.met && y > .68 && y < .9 && (_x - a.x).abs() < .15) {
          if (a.star) {
            _sea.removeAt(i);
            _got++;
            final z = sceneSize, at = Offset(a.x * z.width, y * z.height);
            cheer(at);
            bits(at, Bit.bubble, 6);
          } else {
            _sea[i] = (x: a.x, y: y, star: false, met: true);
            _bumps++;
            app.sound.fx(Fx.no);
          }
        } else {
          _sea[i] = (x: a.x, y: y, star: a.star, met: a.met);
        }
      }
    });
    if (_got >= _need) later(400, win);
  }

  void _go(Offset at) => _to = (at.dx / sceneSize.width).clamp(.12, .88);

  @override
  (Offset, Offset)? handOver(Size z) =>
      (Offset(z.width * _x, z.height * (_swimmer + .04)), Offset(z.width * (_x < .5 ? .85 : .15), z.height * (_swimmer + .04)));
  @override
  Duration get handAfter => const Duration(milliseconds: 1500);

  @override
  String get says => over
      ? t('سباحة رائعة!', 'Great swimming!')
      : g(
          'اسبحي بإصبعك إلى نجوم البحر، وابتعدي عن القنديل',
          'اسبح بإصبعك إلى نجوم البحر، وابتعد عن القنديل',
          'Swim with your finger to the starfish, away from the jellyfish',
        );
  @override
  String get praise => t('جمعت نجوم البحر كلها. ما أنشطك!', 'You collected all the starfish!');
  @override
  Widget get background => Image.asset(img('r/hb-pool-bg'), fit: BoxFit.cover);
  @override
  Widget get corner => counter(_got, _need, icon: 'r/ho-star');

  Widget _ring(double s) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(child: Image.asset(img('r/ho-ring'), fit: BoxFit.contain)),
      Positioned(
        left: s * .12,
        top: s * -.16,
        width: s * .76,
        height: s * .76,
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(s * .34), bottom: Radius.circular(s * .38)),
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxWidth: s * .76 * 2.18,
            maxHeight: s * .76 * 2.18 * 1.5,
            child: Transform.translate(
              offset: Offset(0, -s * .07),
              child: Doll(boy ? const {'t': '7', 'b': '7', 's': '7', 'h': '7'} : const {'w': '1'}, boy: boy, face: over && !boy ? 'joy' : ''),
            ),
          ),
        ),
      ),
    ],
  );

  @override
  List<Widget> stage(Size z) {
    final s = min(z.width * .4, z.height * .3) * (over ? 1.4 : 1), o = min(z.width * .19, 84.0);
    return [
      if (!over)
        for (final a in _sea)
          Positioned(
            left: a.x * z.width - o / 2,
            top: a.y * z.height - o / 2,
            width: o,
            height: o,
            child: Image.asset(img(a.star ? 'r/ho-star' : 'r/ho-jelly'), fit: BoxFit.contain),
          ),
      Positioned(
        key: const ValueKey('swimmer'),
        left: (over ? .5 : _x) * z.width - s / 2,
        top: (over ? .44 : _swimmer) * z.height - s / 2,
        width: s,
        height: s,
        child: Shake(
          times: _bumps,
          child: Transform.rotate(
            angle: over ? 0 : ((_to - _x) * .8).clamp(-.3, .3),
            child: Floaty(amount: 4, tilt: .04, period: const Duration(milliseconds: 1600), child: _ring(s)),
          ),
        ),
      ),
      if (!over)
        // the key keeps the finger's hold while starfish come and go
        Positioned.fill(
          key: const ValueKey('finger'),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _go(d.localPosition),
            onPanStart: (d) => _go(d.localPosition),
            onPanUpdate: (d) => _go(d.localPosition),
          ),
        ),
    ];
  }

  @override
  Widget get tray => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < _need; i++)
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _got ? const Color(0xFFFFF1AE) : const Color(0x99203563),
              border: Border.all(color: i < _got ? goldLine : const Color(0xAAFFFFFF), width: 1.5),
            ),
            child: Opacity(
              opacity: i < _got ? 1 : .35,
              child: Image.asset(img('r/ho-star'), fit: BoxFit.contain),
            ),
          ),
        ),
    ],
  );
  @override
  double trayHeight(bool short) => short ? 52 : 70;
}
