import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// The decorations of the room. Every piece has one place in the room's picture and a size that fits it;
/// a place holds one piece. A place: x, bottom, layer, in % of the 3:4 picture: her room, his room.
typedef Place = (double, double, int);
const decorPlaces = <String, (Place, Place)>{
  'hang': ((65, 24, 0), (65, 24, 0)),
  'wall': ((58, 34.5, 0), (65, 31.5, 0)),
  'shelf': ((70.5, 27.5, 0), (67, 45, 0)),
  'sill': ((13.5, 43, 0), (13.5, 43, 0)),
  'bed': ((11, 53.5, 1), (13, 54, 1)),
  'side': ((10, 75, 2), (10, 75, 2)),
  'rugl': ((21, 86, 3), (21, 86, 3)),
  'rugr': ((74, 87, 3), (74, 87, 3)),
  'back': ((77, 70, 2), (77, 70, 2)),
};

/// Piece: its place and its width in %.
const decorPieces = <String, (String, double)>{
  'stars': ('hang', 26),
  'crescent': ('wall', 12.5),
  'shelf': ('shelf', 17),
  'lantern': ('sill', 10),
  'teddy': ('bed', 15),
  'plant': ('side', 18),
  'vase': ('side', 17),
  'cushion': ('rugl', 21),
  'petbed': ('rugl', 22),
  'moon': ('rugr', 17),
  'ty-train': ('rugr', 19),
  'ty-dino': ('rugr', 18),
  'house': ('back', 21),
  'ty-blocks': ('back', 16),
  'ty-rocket': ('back', 14),
};

/// What can be chosen in her room and in his.
const decorHers = ['stars', 'crescent', 'shelf', 'lantern', 'teddy', 'plant', 'vase', 'cushion', 'petbed', 'moon', 'ty-train', 'house', 'ty-blocks'];
const decorHis = ['stars', 'crescent', 'shelf', 'lantern', 'teddy', 'plant', 'cushion', 'moon', 'ty-train', 'ty-dino', 'house', 'ty-blocks', 'ty-rocket'];

/// A soft colour change that brings a piece to the colours of a set: hue in degrees, saturation, brightness.
typedef Tint = (double, double, double);
const Tint _blue = (-138, 1.05, .86), _soft = (0, .62, 1.08), _softRed = (-28, .62, 1.08), _calm = (0, .8, 1), _calmer = (0, .75, 1);

/// A matched set: id, Arabic, English, pieces, tints of its own.
typedef DecorSet = (String, String, String, List<String>, Map<String, Tint>);
const decorSetsHers = <DecorSet>[
  ('rose', 'ركن الورود', 'Rose corner', ['stars', 'shelf', 'vase', 'teddy', 'cushion', 'house'], {}),
  ('moon', 'ليلة القمر', 'Moonlit night', ['stars', 'crescent', 'lantern', 'plant', 'cushion', 'moon'], {'cushion': (-72, .85, 1)}),
  ('play', 'ركن اللعب', 'Play corner', ['shelf', 'crescent', 'teddy', 'plant', 'petbed', 'ty-train', 'ty-blocks'], {'ty-train': _softRed, 'ty-blocks': _soft}),
];
const decorSetsHis = <DecorSet>[
  ('stars', 'سماء النجوم', 'Starry sky', ['stars', 'crescent', 'lantern', 'cushion', 'moon', 'ty-rocket'], {'cushion': _blue, 'ty-rocket': _calm}),
  ('toys', 'ركن الألعاب', 'Toy corner', ['shelf', 'teddy', 'plant', 'ty-train', 'ty-blocks'], {'ty-train': _calm, 'ty-blocks': _calm}),
  ('wood', 'ركن الطبيعة', 'Nature corner', ['crescent', 'plant', 'teddy', 'cushion', 'ty-dino', 'house'], {'cushion': (-190, .7, .85), 'ty-dino': _calmer}),
];
const _baseHers = <String, Tint>{'ty-train': _softRed, 'ty-blocks': _soft, 'ty-dino': _soft, 'ty-rocket': _soft};
const _baseHis = <String, Tint>{'cushion': _blue, 'petbed': (-70, .9, .9), 'ty-train': _calm, 'ty-blocks': _calm, 'ty-rocket': _calm, 'ty-dino': _calmer};

List<DecorSet> decorSets(bool boy) => boy ? decorSetsHis : decorSetsHers;
DecorSet? decorSet(String? id, bool boy) => decorSets(boy).where((s) => s.$1 == id).firstOrNull;
Tint? decorTint(String piece, String? set, bool boy) => decorSet(set, boy)?.$5[piece] ?? (boy ? _baseHis : _baseHers)[piece];
String decorPicture(String piece) => piece.contains('-') ? 'r/$piece' : 'r/dy-$piece';

/// The same matrices as CSS hue-rotate, saturate and brightness, in this order.
ColorFilter tintFilter(Tint t) {
  final (deg, s, b) = t;
  final c = cos(deg * pi / 180), n = sin(deg * pi / 180);
  const r = .213, g = .715, l = .072;
  final hue = [
    [r + c * (1 - r) - n * r, g - c * g - n * g, l - c * l + n * (1 - l)],
    [r - c * r + n * .143, g + c * (1 - g) + n * .140, l - c * l - n * .283],
    [r - c * r - n * (1 - r), g - c * g + n * g, l + c * (1 - l) + n * l],
  ];
  final sat = [
    [r + (1 - r) * s, g - g * s, l - l * s],
    [r - r * s, g + (1 - g) * s, l - l * s],
    [r - r * s, g - g * s, l + (1 - l) * s],
  ];
  double m(int i, int j) => b * (sat[i][0] * hue[0][j] + sat[i][1] * hue[1][j] + sat[i][2] * hue[2][j]);
  return ColorFilter.matrix([
    for (var i = 0; i < 3; i++) ...[m(i, 0), m(i, 1), m(i, 2), 0, 0],
    ...[0, 0, 0, 1, 0],
  ]);
}

/// One piece in the colours of its set.
class DecorPiece extends StatelessWidget {
  const DecorPiece(this.piece, {super.key, this.set, required this.boy});
  final String piece;
  final String? set;
  final bool boy;
  @override
  Widget build(BuildContext context) {
    final pic = Image.asset(img(decorPicture(piece)), fit: BoxFit.contain, gaplessPlayback: true), tint = decorTint(piece, set, boy);
    return tint == null ? pic : ColorFiltered(colorFilter: tintFilter(tint), child: pic);
  }
}

/// The pieces at their places over the room's picture, which covers the same box from its middle.
class RoomDecor extends StatelessWidget {
  const RoomDecor(this.pieces, {super.key, this.set, required this.boy, this.night = false, this.arriving = false});
  final Iterable<String> pieces;
  final String? set;
  final bool boy, night, arriving;

  @override
  Widget build(BuildContext context) {
    Place at(String k) => boy ? decorPlaces[decorPieces[k]!.$1]!.$2 : decorPlaces[decorPieces[k]!.$1]!.$1;
    final l = pieces.where(decorPieces.containsKey).toList()..sort((a, b) => at(a).$3 - at(b).$3);
    final all = LayoutBuilder(
      builder: (_, c) {
        final w = max(c.maxWidth, c.maxHeight * .75), h = w * 4 / 3, dx = (c.maxWidth - w) / 2, dy = (c.maxHeight - h) / 2;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, k) in l.indexed)
              () {
                final (x, y, layer) = at(k);
                final s = w * decorPieces[k]!.$2 / 100, floor = layer > 1, rug = decorPieces[k]!.$1 == 'rugl';
                final soft = floor || decorPieces[k]!.$1 == 'sill' || decorPieces[k]!.$1 == 'bed';
                final piece = Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (soft)
                      Positioned(
                        left: s * .05,
                        right: s * .05,
                        bottom: rug ? s * .1 : (floor ? -s * .03 : 0),
                        height: s * (floor ? .2 : .12),
                        child: const DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: OvalBorder(),
                            gradient: RadialGradient(colors: [Color(0x805A321A), Color(0x005A321A)], stops: [0, .95]),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      child: DecorPiece(k, set: set, boy: boy),
                    ),
                  ],
                );
                return Positioned(
                  key: ValueKey(k),
                  left: dx + w * x / 100 - s / 2,
                  top: dy + h * y / 100 - s + (rug ? s * .1 : 0),
                  width: s,
                  height: s,
                  child: arriving
                      ? TweenAnimationBuilder<double>(
                          key: ValueKey('$set'),
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 420 + 80 * i),
                          curve: Interval(80 * i / (420 + 80 * i), 1, curve: Curves.easeOutBack),
                          builder: (_, v, p) => Transform.scale(scale: v.clamp(0, 2), child: p),
                          child: piece,
                        )
                      : piece,
                );
              }(),
          ],
        );
      },
    );
    return IgnorePointer(
      child: night ? ColorFiltered(colorFilter: tintFilter(const (0, .9, .8)), child: all) : all,
    );
  }
}
