import 'dart:math';

import 'package:flutter/foundation.dart';

import 'content.dart';

/// The verse race: the car moves each time the child picks the next word of the ayah.
class Race extends ChangeNotifier {
  Race(this.surah, List<Surah> all, {required int age, Random? random}) : _r = random ?? Random() {
    final n = surah.verses.length;
    // up to four ayahs and about thirty words, from a random place
    var a = _r.nextInt(n), b = a, w = wordsOf(surah.verses[a]).length;
    int len(int i) => wordsOf(surah.verses[i]).length;
    while (b < n - 1 && b - a < 3 && w + len(b + 1) <= 30) {
      w += len(++b);
    }
    while (a > 0 && b - a < 3 && w + len(a - 1) <= 30) {
      w += len(--a);
    }
    first = a;
    last = b;
    for (var i = a; i <= b; i++) {
      words.addAll([for (final x in wordsOf(surah.verses[i])) (x, i)]);
    }
    _wrong = age <= 4 ? 1 : 2;
    final seen = <String>{};
    for (final s in [surah, ...all]) {
      for (final v in s.verses) {
        for (final x in wordsOf(v)) {
          if (seen.add(bare(x))) _pool.add(x);
        }
      }
      if (_pool.length >= 12) break;
    }
    _deal();
  }

  final Surah surah;
  final Random _r;
  late final int first, last;
  late final int _wrong;
  final words = <(String, int)>[];
  final _pool = <String>[];
  List<String> options = [];
  int at = 0, mistakes = 0;

  bool get over => at >= words.length;
  double get progress => at / words.length;
  int get ayahNow => over ? last : words[at].$2;
  bool get won => over && mistakes <= 2;
  int get medal => mistakes <= 2
      ? 3
      : mistakes <= 5
      ? 2
      : 1;

  void _deal() {
    if (over) return;
    final right = words[at].$1, others = _pool.where((w) => bare(w) != bare(right)).toList()..shuffle(_r);
    options = [right, ...others.take(_wrong)]..shuffle(_r);
  }

  bool pick(String w) {
    if (over) return false;
    if (bare(w) != bare(words[at].$1)) {
      mistakes++;
      notifyListeners();
      return false;
    }
    at++;
    _deal();
    notifyListeners();
    return true;
  }
}
