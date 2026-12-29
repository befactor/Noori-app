import 'dart:async';

import 'package:flutter/foundation.dart';

import 'content.dart';
import 'sound.dart';
import 'store.dart';
import 'teacher.dart';

enum Phase { listen, repeat, link, done }

enum Turn { reciter, child, praise }

/// The memorization lesson: hear the whole surah, then hear and repeat each ayah five times,
/// linking back to the first ayah after each new one. The child needs one button only.
class Lesson extends ChangeNotifier {
  Lesson({required this.surah, required this.store, required this.sound, required this.teacher, required this.reciter}) {
    final heard = store.listened(surah.id) && !store.memorized(surah.id);
    phase = heard ? Phase.repeat : Phase.listen;
    ay = heard ? store.ayahOf(surah.id).clamp(0, surah.verses.length - 1) : 0;
    cur = ay;
  }

  static const rounds = 5;
  final Surah surah;
  final AppStore store;
  final Sound sound;
  final Teacher teacher;
  Reciter reciter;

  late Phase phase;
  Turn turn = Turn.reciter;

  /// The ayah being memorized, the ayah on screen now, and how many rounds are finished.
  late int ay, cur;
  int rep = 0;
  bool paused = false;

  /// True when the reciter can't be heard (no internet and not saved): the child reads and taps.
  bool silent = false;

  /// Set when finishing an ayah completed today's portion.
  bool portionReached = false;

  /// 0..1 of the time given to the child to repeat.
  final childTime = ValueNotifier<double>(0);

  /// The child's own choice: true hides the words until they are shown again; false shows them until the next ayah.
  /// Null leaves it to the lesson, which hides a little more on every round.
  bool? _hide;

  /// Another screen used the loudspeaker while the lesson waited, so the ayah has to be read again.
  bool cut = false;

  int _token = 0;
  bool _closed = false;
  Completer<void>? _said;
  Completer<void>? _go;

  bool _ok(int my) => my == _token && !_closed;

  void start() => unawaited(_run(++_token));

  Future<void> _hold() async {
    while (paused && !_closed) {
      await (_go ??= Completer<void>()).future;
    }
  }

  Future<Duration?> _teach(int my, int from, int to) async {
    var total = Duration.zero;
    for (var i = from; i <= to; i++) {
      await _hold();
      if (!_ok(my)) return null;
      turn = Turn.reciter;
      cur = i;
      notifyListeners();
      if (silent) continue;
      try {
        total += await sound.reciteAyah(reciter, surah.id, i + 1);
      } on AudioUnavailable {
        silent = true;
      }
      if (!_ok(my)) return null;
    }
    return total;
  }

  /// The child's turn ends by itself after enough time, or at once when they tap the big button.
  Future<void> _child(int my, Duration heard) async {
    await _hold();
    if (!_ok(my)) return;
    turn = Turn.child;
    childTime.value = 0;
    _said = Completer<void>();
    notifyListeners();
    final total = Duration(milliseconds: (heard.inMilliseconds * 1.15 + 1200).round().clamp(3000, 90000));
    const step = Duration(milliseconds: 100);
    var spent = Duration.zero;
    while (_ok(my) && !_said!.isCompleted) {
      await Future.any([Future<void>.delayed(step), _said!.future]);
      if (!_ok(my)) return;
      if (silent || paused) continue;
      spent += step;
      childTime.value = (spent.inMilliseconds / total.inMilliseconds).clamp(0, 1);
      if (spent >= total) break;
    }
  }

  void _keep() => store.keepPlace(surah.id, heard: true, ayah: ay);

  Future<void> _run(int my) async {
    final n = surah.verses.length;
    unawaited(sound.saveSurah(reciter, surah));
    if (phase == Phase.listen) {
      store.keepPlace(surah.id, heard: false);
      if (await _teach(my, cur, n - 1) == null) return;
      if (silent) {
        await _child(my, Duration.zero);
        if (!_ok(my)) return;
      }
      phase = Phase.repeat;
      ay = 0;
      rep = 0;
    }
    _keep();
    while (_ok(my) && phase != Phase.done) {
      if (phase == Phase.repeat) {
        while (rep < rounds) {
          final d = await _teach(my, ay, ay);
          if (d == null) return;
          await _child(my, d);
          if (!_ok(my)) return;
          rep++;
          sound.fx(Fx.ok);
          notifyListeners();
        }
        turn = Turn.praise;
        portionReached = store.countAyah() || portionReached;
        notifyListeners();
        await teacher.praise();
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (!_ok(my)) return;
        if (ay > 0) {
          phase = Phase.link;
        } else if (n == 1) {
          phase = Phase.done;
        } else {
          _next();
        }
      } else {
        final d = await _teach(my, 0, ay);
        if (d == null) return;
        await _child(my, d);
        if (!_ok(my)) return;
        if (ay + 1 >= n) {
          phase = Phase.done;
        } else {
          _next();
        }
      }
    }
    if (!_ok(my)) return;
    store.memorized(surah.id) ? store.review(surah.id) : store.finishSurah(surah.id);
    notifyListeners();
  }

  void _next() {
    ay++;
    if (_hide == false) _hide = null;
    rep = 0;
    phase = Phase.repeat;
    _keep();
  }

  /// The big button on the child's turn: "I said it".
  void saidIt() {
    if (turn == Turn.child && _said != null && !_said!.isCompleted) _said!.complete();
  }

  void togglePause() {
    if (paused && cut) return _again();
    paused = !paused;
    if (paused) {
      unawaited(sound.pause());
    } else {
      if (turn == Turn.reciter) unawaited(sound.resume());
      _go?.complete();
      _go = null;
    }
    notifyListeners();
  }

  void _start() {
    _token++;
    unawaited(sound.stop());
    cut = false;
    if (paused) {
      paused = false;
      _go?.complete();
      _go = null;
    }
    silent = false; // the internet may be back
  }

  /// The same place again: the reciter reads the ayah from its start, the child's turn just goes on.
  void _again() {
    cut = false;
    if (turn != Turn.reciter) return togglePause();
    _start();
    if (phase != Phase.listen) cur = ay;
    notifyListeners();
    start();
  }

  void _jump(void Function() change) {
    _start();
    change();
    rep = 0;
    cur = ay;
    if (_hide == false) _hide = null;
    if (!store.memorized(surah.id) && phase != Phase.listen) _keep();
    notifyListeners();
    start();
  }

  /// To repeat any ayah that the child chooses.
  void goTo(int ayah) => _jump(() {
    ay = ayah.clamp(0, surah.verses.length - 1);
    phase = Phase.repeat;
  });

  /// The ayah on the screen as the place in the surah.
  int get at => phase == Phase.listen ? cur : ay;
  bool get hasNext => at < surah.verses.length - 1;
  void next() {
    if (hasNext) goTo(at + 1);
  }

  void restart() => _jump(() {
    ay = 0;
    phase = Phase.listen;
  });

  /// 0..1 through the whole lesson.
  double get done => switch (phase) {
    Phase.listen => .03,
    Phase.done => 1,
    _ => .05 + .95 * (ay + (phase == Phase.link ? .9 : rep / rounds * .8)) / surah.verses.length,
  };

  /// How many words hide on the child's turn: a little more on every round.
  int get hideLevel {
    if (_hide != null) return _hide! ? 9 : 0;
    if (turn != Turn.child || silent) return 0;
    if (phase == Phase.repeat) return const [0, 0, 1, 2, 3][rep.clamp(0, 4)];
    return phase == Phase.link ? 1 : 0;
  }

  static bool hidden(int level, int word) => switch (level) {
    0 => false,
    1 => word % 3 == 2,
    2 => word % 3 != 0,
    3 => word > 0,
    _ => true,
  };

  bool get hides => hideLevel > 0;
  void toggleHide() {
    _hide = !hides;
    notifyListeners();
  }

  /// Ends the lesson before its screen goes away, so that it does not silence the next one.
  void end() {
    if (_closed) return;
    _closed = true;
    _token++;
    if (_said != null && !_said!.isCompleted) _said!.complete();
    _go?.complete();
    _go = null;
    unawaited(sound.stop());
  }

  @override
  void dispose() {
    end();
    childTime.dispose();
    super.dispose();
  }
}
