import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/clothes.dart';
import '../core/room.dart';
import '../core/theme.dart';

/// The girl of "My room", or the boy, with everything worn. All pictures share one canvas, so they are only stacked.
class Doll extends StatelessWidget {
  const Doll(this.on, {super.key, this.face = '', this.small = false, this.boy = false});
  final Outfit on;
  final bool boy;

  /// '', joy, open, chew, sleep or teeth.
  final String face;

  /// For a small picture of her: less memory.
  final bool small;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2 / 3,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (boy)
          for (final p in boyLayers(on, face)) _pic('r/bo-$p')
        else
          for (final (p, cut) in layersOf(on))
            if (p == 'girl')
              // the umbrella is drawn with its own hand
              on['g'] == '3'
                  ? ClipPath(clipper: const _NoHand(), child: _pic('r/gr-girl${face.isEmpty ? '' : '-$face'}'))
                  : _pic('r/gr-girl${face.isEmpty ? '' : '-$face'}')
            else if (cut)
              ClipRect(clipper: const _AboveBoots(), child: _pic('r/gr-$p'))
            else
              _pic('r/gr-$p'),
      ],
    ),
  );

  Widget _pic(String p) => Image.asset(img(p), fit: BoxFit.fill, gaplessPlayback: true, cacheWidth: small ? 240 : null, excludeFromSemantics: true);
}

class _AboveBoots extends CustomClipper<Rect> {
  const _AboveBoots();
  @override
  Rect getClip(Size z) => Rect.fromLTWH(0, 0, z.width, z.height * .846);
  @override
  bool shouldReclip(_AboveBoots old) => false;
}

class _NoHand extends CustomClipper<Path> {
  const _NoHand();
  @override
  Path getClip(Size z) => Path()
    ..addPolygon([
      Offset.zero,
      Offset(z.width, 0),
      Offset(z.width, z.height * .48),
      Offset(z.width * .67, z.height * .48),
      Offset(z.width * .67, z.height),
      Offset(0, z.height),
    ], true);
  @override
  bool shouldReclip(_NoHand old) => false;
}

/// One piece of clothing, cut out of its canvas so that it fills a square.
class Piece extends StatelessWidget {
  const Piece(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final his = id[0] == 'B';
      final (x, y, bw, bh) = (his ? boyBox : clothesBox)[id] ?? (0, 0, 100, 100);
      // the bag's strap is far from the bag itself
      final w = (id == 'g1' ? bw * .62 : bw) / 100, h = bh * 1.5 / 100, side = min(c.maxWidth, c.maxHeight), k = side * .94 / max(w, h);
      return ClipRect(
        child: SizedBox.square(
          dimension: side,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: side / 2 - (x / 100 + w / 2) * k,
                top: side / 2 - (y * 1.5 / 100 + h / 2) * k,
                width: k,
                height: k * 1.5,
                child: Image.asset(img(his ? 'r/bo-${id.substring(1)}' : 'r/gr-$id'), fit: BoxFit.fill, excludeFromSemantics: true),
              ),
            ],
          ),
        ),
      );
    },
  );
}
