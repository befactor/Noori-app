import 'dart:ui' show Color;

import 'content.dart';
import 'theme.dart';

/// The file of a sticker. As in the web app, a name without a folder lives in r/.
String stickerImg(String k) => img(k.startsWith('g/') || k.startsWith('n/') ? k : 'r/$k');

/// Stickers of one kind, to choose from.
class StickerFamily {
  const StickerFamily(this.icon, this.ar, this.en, this.pictures);
  final String icon, ar, en;
  final List<String> pictures;
}

/// What a child can achieve. [kind]: q a surah, t takes a length of time, w in the child's own words.
class Achievement {
  const Achievement(this.picture, this.ar, this.en, this.kind);
  final String picture, ar, en, kind;
  String get arHer => ar.replaceAll('لطيفا', 'لطيفة');
}

/// For how long: the word on the button, and what is added to the name of the achievement.
typedef StickerTime = ({String ar, String en, String addAr, String addEn});

/// A place to stick on, with the stickers that suit it.
class StickerScene {
  const StickerScene(this.id, this._picture, this.ar, this.en, this.pictures);
  final String id, _picture, ar, en;
  final List<String> pictures;
  String picture({required bool girl}) => stickerImg(id == 'room' && !girl ? 'br-room-pm' : _picture);

  /// Width to height.
  static const ratio = 4 / 5;
  static const most = 40;
}

/// Texts and pictures of the album and the scenes, as they are in ../public/stickers.js.
class AlbumContent {
  const AlbumContent(this.families, this.achievements, this.times, this.scenes, this._big, this.papers);
  final List<StickerFamily> families;
  final List<Achievement> achievements;
  final List<StickerTime> times;
  final List<StickerScene> scenes;
  final Map<String, double> _big;
  final List<(Color, Color)> papers;

  /// Things as they are beside each other: the width of each, in parts of a hundred of the scene.
  double sizeOf(String k) => _big[k] ?? 20;

  static AlbumContent parse(Json j) {
    List<List> rows(String k) => (j[k] as List).cast<List>();
    Color colour(Object? c) => Color(0xFF000000 | int.parse('$c'.substring(1), radix: 16));
    return AlbumContent(
      [for (final x in rows('FAM')) StickerFamily('${x[0]}', '${x[1]}', '${x[2]}', (x[3] as List).cast<String>())],
      [for (final x in rows('ACH')) Achievement('${x[0]}', '${x[1]}', '${x[2]}', '${x[3]}')],
      [for (final x in rows('DUR')) (addAr: '${x[0]}', ar: '${x[1]}', en: '${x[2]}', addEn: x.length > 3 ? '${x[3]}' : '')],
      [for (final x in rows('SCN')) StickerScene('${x[0]}', '${x[1]}', '${x[3]}', '${x[4]}', (x[5] as List).cast<String>())],
      {for (final e in (j['BIG'] as Json).entries) e.key: (e.value as num).toDouble()},
      [for (final x in rows('PAPER')) (colour(x[0]), colour(x[1]))],
    );
  }
}

/// One sticker of the album.
typedef AlbumSticker = ({String picture, String? name, String? day, bool own});

/// One sticker in a scene: its centre and its width in parts of a hundred of the scene.
class Stuck {
  const Stuck(this.picture, this.x, this.y, this.size, {this.turned = false});
  final String picture;
  final double x, y, size;
  final bool turned;
  Stuck at(double x, double y) => Stuck(picture, _in(x), _in(y), size, turned: turned);
  Stuck get bigger => Stuck(picture, x, y, (size * 1.2).roundToDouble().clamp(6, 70), turned: turned);
  Stuck get smaller => Stuck(picture, x, y, (size / 1.2).roundToDouble().clamp(6, 70), turned: turned);
  Stuck get flipped => Stuck(picture, x, y, size, turned: !turned);
  static double _in(double v) => (v.clamp(2, 98) * 10).round() / 10;

  static Stuck? read(Object? x) => x is List && x.length > 3
      ? Stuck('${x[0]}', (x[1] as num).toDouble(), (x[2] as num).toDouble(), (x[3] as num).toDouble(), turned: x.length > 4 && x[4] == 1)
      : null;
  List<Object> get record => [picture, x, y, size, turned ? 1 : 0];
}
