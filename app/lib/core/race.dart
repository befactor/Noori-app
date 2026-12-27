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

/// The race for a child who does not read yet: hear an ayah and repeat it, then find the lantern that says the same ayah.
class ListenRace {
  ListenRace(this.surah, {required int age, required int known, Random? random}) : _r = random ?? Random() {
    final n = surah.verses.length, hi = known.clamp(0, n - 1);
    int len(int i) => wordsOf(surah.verses[i]).length;
    // up to three short ayahs in a row from what the child already knows
    final runs = <(int, int)>[];
    for (var a = 0; a <= hi; a++) {
      var k = a, c = len(a);
      while (k < hi && k - a < 2 && c + len(k + 1) <= 26) {
        c += len(++k);
      }
      runs.add((a, k));
    }
    final best = runs.map((x) => x.$2 - x.$1).reduce(max), of = runs.where((x) => x.$2 - x.$1 == best).toList(), at = of[_r.nextInt(of.length)];
    for (var a = at.$1; a <= at.$2; a++) {
      steps.addAll([(find: false, ayah: a), (find: true, ayah: a)]);
    }
    _lamps = min(age >= 5 ? 3 : 2, n);
    _deal();
  }

  final Surah surah;
  final Random _r;
  late final int _lamps;
  final steps = <({bool find, int ayah})>[];

  /// The ayahs that the lanterns say.
  List<int> options = [];
  int at = 0, mistakes = 0;

  bool get over => at >= steps.length;
  ({bool find, int ayah}) get step => steps[min(at, steps.length - 1)];
  double get progress => at / steps.length;
  bool get won => over && mistakes <= 2;
  int get medal => mistakes <= 2
      ? 3
      : mistakes <= 5
      ? 2
      : 1;

  void _deal() {
    if (over || !step.find) return;
    final v = surah.verses, a = step.ayah;
    // the shortest others, so that a small child does not wait long
    final others = [
      for (var i = 0; i < v.length; i++)
        if (v[i] != v[a]) i,
    ]..sort((x, y) => v[x].length - v[y].length);
    options = [a, ...(others.take(6).toList()..shuffle(_r)).take(_lamps - 1)]..shuffle(_r);
  }

  void next() {
    at++;
    _deal();
  }

  bool pick(int i) {
    if (surah.verses[options[i]] != surah.verses[step.ayah]) {
      mistakes++;
      return false;
    }
    next();
    return true;
  }
}
