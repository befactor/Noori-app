import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Filling the white parts of a line drawing with colour.
class Coloring {
  /// [lines] is the drawing in RGBA; where it is drawn, colour stops.
  Coloring(this.w, this.h, Uint8List lines) : wall = Uint8List(w * h), rgba = Uint8List(w * h * 4) {
    for (var i = 0; i < w * h; i++) {
      if (lines[i * 4 + 3] > 110) wall[i] = 1;
    }
  }

  final int w, h;
  final Uint8List wall;

  /// The colours laid so far.
  final Uint8List rgba;

  int _at(int i) => rgba[i * 4 + 3] == 0 ? 0 : 0xFF000000 | rgba[i * 4] << 16 | rgba[i * 4 + 1] << 8 | rgba[i * 4 + 2];

  void clear() => rgba.fillRange(0, rgba.length, 0);

  /// The nearest white place to a finger that landed on a line, or -1.
  int _free(int x, int y) {
    for (var r = 0; r < 14; r++) {
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          if (dx.abs() != r && dy.abs() != r) continue;
          final a = x + dx, b = y + dy;
          if (a >= 0 && b >= 0 && a < w && b < h && wall[b * w + a] == 0) return b * w + a;
        }
      }
    }
    return -1;
  }

  /// Fills the part at (x, y). Gives the colour that was there, for undo; null when nothing changed.
  /// [color] 0 clears the part.
  int? fill(int x, int y, int color) {
    final start = _free(x.clamp(0, w - 1), y.clamp(0, h - 1));
    if (start < 0) return null;
    final before = _at(start);
    if (before == color) return null;
    final seen = Uint8List(w * h), stack = <int>[start];
    final a = color >>> 24, r = color >> 16 & 255, g = color >> 8 & 255, b = color & 255;
    void put(int i) {
      rgba[i * 4] = r;
      rgba[i * 4 + 1] = g;
      rgba[i * 4 + 2] = b;
      rgba[i * 4 + 3] = a;
    }

    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      if (seen[i] == 1 || wall[i] == 1) continue;
      final row = i ~/ w * w;
      var from = i, to = i;
      while (from > row && wall[from - 1] == 0 && seen[from - 1] == 0) {
        from--;
      }
      while (to < row + w - 1 && wall[to + 1] == 0 && seen[to + 1] == 0) {
        to++;
      }
      var up = false, down = false;
      for (var k = from; k <= to; k++) {
        seen[k] = 1;
        put(k);
        if (k >= w) {
          final open = wall[k - w] == 0 && seen[k - w] == 0;
          if (open && !up) stack.add(k - w);
          up = open;
        }
        if (k < w * (h - 1)) {
          final open = wall[k + w] == 0 && seen[k + w] == 0;
          if (open && !down) stack.add(k + w);
          down = open;
        }
      }
      // the colour goes a little under the line, so no white edge shows
      for (var n = 1; n <= 3; n++) {
        if (from - n >= row && wall[from - n] == 1) put(from - n);
        if (to + n < row + w && wall[to + n] == 1) put(to + n);
      }
    }
    return before;
  }
}

/// The child's finished pictures, kept on the device only.
class ArtFiles {
  ArtFiles({Future<Directory> Function()? folder}) : _folder = folder ?? getApplicationSupportDirectory;
  final Future<Directory> Function() _folder;

  Future<File?> file(int child, String page) async {
    try {
      return File('${(await _folder()).path}/art/$child/$page.png');
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, Uint8List>> all(int child, List<String> pages) async {
    final out = <String, Uint8List>{};
    for (final p in pages) {
      final f = await file(child, p);
      if (f != null && await f.exists()) out[p] = await f.readAsBytes();
    }
    return out;
  }

  Future<void> save(int child, String page, Uint8List png) async {
    final f = await file(child, page);
    if (f == null) return;
    await f.parent.create(recursive: true);
    await f.writeAsBytes(png, flush: true);
  }

  /// The drawings of a child that was removed from the app go with them.
  Future<void> forget(int child) async {
    final d = (await file(child, 'x'))?.parent;
    if (d != null && await d.exists()) await d.delete(recursive: true);
  }
}
