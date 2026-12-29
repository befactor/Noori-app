import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'content.dart';

/// Checking a recitation: the phone turns what it hears into words, and the words are compared with the ayahs.
/// The comparison is that of ../public/index.html (norm, lev, compare).

/// The letters alone, without the hamza on the line, which phones often leave out.
String plainLetters(String s) => bare(s).replaceAll('ء', '');

int lev(String a, String b) {
  var row = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      next.add(min(min(next[j - 1] + 1, row[j] + 1), row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1)));
    }
    row = next;
  }
  return row.last;
}

/// The separate letters that open some surahs are read by their names, which a phone writes in many ways: never judged.
const _openings = {'الم', 'المص', 'الر', 'المر', 'كهيعص', 'طه', 'طسم', 'طس', 'يس', 'ص', 'حم', 'عسق', 'ق', 'ن'};

int _slack(String w) => max(1, w.length ~/ 3);

/// Whether each word of [verses], as [wordsOf] cuts them, was heard, in order.
List<bool> compareWords(List<String> verses, String said) {
  final words = <String>[], free = <bool>[];
  for (final (i, v) in verses.indexed) {
    for (final w in wordsOf(v)) {
      final n = plainLetters(w).replaceAll(' ', '');
      words.add(n);
      free.add(n.isEmpty || (i < 2 && _openings.contains(n)));
    }
  }
  final heard = plainLetters(said).split(' ').where((w) => w.isNotEmpty).toList();
  final ok = List<bool>.of(free);
  if (heard.isEmpty) return ok;
  // the best way to put the heard words beside the ayah's words, in order
  final n = words.length, m = heard.length;
  if (n * m <= 1000000) {
    bool same(int i, int j) => !free[i] && lev(words[i], heard[j]) <= _slack(words[i]);
    final cost = [for (var i = 0; i <= n; i++) Int32List(m + 1)], hit = [for (var i = 0; i < n; i++) List.filled(m, false)];
    for (var i = 0; i <= n; i++) {
      for (var j = 0; j <= m; j++) {
        if (i == 0 || j == 0) {
          cost[i][j] = i + j;
          continue;
        }
        final h = hit[i - 1][j - 1] = same(i - 1, j - 1);
        cost[i][j] = min(cost[i - 1][j - 1] + (h ? 0 : 1), min(cost[i - 1][j], cost[i][j - 1]) + 1);
      }
    }
    for (var i = n, j = m; i > 0 && j > 0;) {
      // of two equal ways the one that puts the heard words at the start: the child is not at the end yet
      if (cost[i][j] == cost[i - 1][j] + 1) {
        i--;
      } else if (hit[i - 1][j - 1] && cost[i][j] == cost[i - 1][j - 1]) {
        ok[--i] = true;
        j--;
      } else if (cost[i][j] == cost[i - 1][j - 1] + 1) {
        i--;
        j--;
      } else {
        j--;
      }
    }
  }
  // a phone may join two words or cut one in two, so the letters alone are compared as well
  final byLetters = _letters(words, free, heard.join());
  for (var i = 0; i < ok.length; i++) {
    ok[i] = ok[i] || byLetters[i];
  }
  return ok;
}

List<bool> _letters(List<String> words, List<bool> free, String b) {
  final a = [for (final (i, w) in words.indexed) free[i] ? '' : w].join(), n = a.length, m = b.length;
  final none = List.filled(words.length, false);
  if (n == 0 || n * m > 16000000) return none;
  final way = Uint8List((n + 1) * (m + 1)); // 0 both, 1 a letter that was not heard, 2 a letter too much
  var row = Int32List(m + 1);
  for (var j = 0; j <= m; j++) {
    row[j] = j;
    way[j] = 2;
  }
  for (var i = 1; i <= n; i++) {
    final next = Int32List(m + 1);
    next[0] = i;
    way[i * (m + 1)] = 1;
    for (var j = 1; j <= m; j++) {
      final same = row[j - 1] + (a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1), gone = row[j] + 1, more = next[j - 1] + 1;
      final best = min(same, min(gone, more));
      next[j] = best;
      way[i * (m + 1) + j] = best == gone
          ? 1
          : best == same
          ? 0
          : 2;
    }
    row = next;
  }
  final wrong = Uint8List(n + 1); // of each letter
  final inside = List.filled(n + 1, 0); // letters too much after it
  for (var i = n, j = m; i > 0 || j > 0;) {
    switch (way[i * (m + 1) + j]) {
      case 0:
        if (a.codeUnitAt(i - 1) != b.codeUnitAt(j - 1)) wrong[i - 1] = 1;
        i--;
        j--;
      case 1:
        wrong[i - 1] = 1;
        i--;
      default:
        inside[i]++;
        j--;
    }
  }
  final out = none;
  for (var w = 0, at = 0; w < words.length; w++) {
    if (free[w]) continue;
    final len = words[w].length;
    var bad = 0;
    for (var k = 0; k < len; k++) {
      bad += wrong[at + k] + (k > 0 ? inside[at + k] : 0);
    }
    out[w] = len > 1 ? bad <= _slack(words[w]) && bad < len : bad == 0;
    at += len;
  }
  return out;
}

/// Why listening ended by itself.
enum EarStop { done, denied, language, offline, failed }

/// The phone's own speech recognition.
abstract class Ear {
  /// Asks for the permissions the first time. False when they are refused or the phone cannot do it.
  Future<bool> open();

  /// [local]: without sending the sound anywhere; ends with [EarStop.language] when the phone cannot do that.
  Future<void> listen({required bool local, required List<String> words, required void Function(String said) heard, required void Function(EarStop why) ended});
  Future<void> stop();

  /// Another Arabic of this phone, after Saudi Arabic was refused. False when it has none.
  Future<bool> otherArabic();
}

Ear ear = PhoneEar();

class PhoneEar implements Ear {
  final _stt = SpeechToText();
  void Function(EarStop)? _ended;
  static const _phone = MethodChannel('rabee/speech');
  static String _locale = 'ar-SA';

  @override
  Future<bool> open() async {
    try {
      return await _stt.initialize(
        onError: (e) => _end(switch (e.errorMsg) {
          'error_permission' || 'error_speech_recognizer_request_not_authorized' => EarStop.denied,
          'error_no_match' || 'error_speech_timeout' || 'error_retry' => EarStop.done,
          'error_network' || 'error_network_timeout' || 'error_server' => EarStop.offline,
          final m when m.contains('language') => EarStop.language,
          _ => EarStop.failed,
        }),
        onStatus: (s) {
          if (s == SpeechToText.doneStatus) _end(EarStop.done);
        },
      );
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  void _end(EarStop why) {
    final e = _ended;
    _ended = null;
    e?.call(why);
  }

  @override
  Future<void> listen({
    required bool local,
    required List<String> words,
    required void Function(String said) heard,
    required void Function(EarStop why) ended,
  }) async {
    if (local && Platform.isIOS && await _phone.invokeMethod<bool>('local', _locale).onError((_, _) => false) != true) return ended(EarStop.language);
    _ended = ended;
    try {
      await _stt.listen(
        onResult: (r) => heard(r.recognizedWords),
        listenOptions: SpeechListenOptions(
          localeId: _locale,
          onDevice: local,
          listenMode: ListenMode.dictation,
          pauseFor: const Duration(seconds: 6),
          listenFor: const Duration(seconds: 55),
          contextualPhrases: words,
        ),
      );
      // some phones refuse without saying so
      Timer(const Duration(milliseconds: 1500), () {
        if (_ended == ended && !_stt.isListening) _end(EarStop.failed);
      });
    } catch (_) {
      _end(local ? EarStop.language : EarStop.failed);
    }
  }

  @override
  Future<void> stop() => _stt.stop();

  @override
  Future<bool> otherArabic() async {
    try {
      final all = [for (final l in await _stt.locales().timeout(const Duration(seconds: 3))) l.localeId];
      final other = all.where((l) => RegExp(r'^ar\b', caseSensitive: false).hasMatch(l.replaceAll('_', '-')) && l.replaceAll('_', '-') != _locale).firstOrNull;
      if (other == null) return false;
      _locale = other;
      return true;
    } catch (_) {
      return false;
    }
  }
}

enum Hearing { ready, listening, checking, done, nothing, denied, offline, failed }

/// One recitation of [verses]. Phones stop listening after a while or at a breath, so it starts again until the child is done.
class Recital extends ChangeNotifier {
  Recital(this.verses, {Ear? by}) : _ear = by ?? ear;
  final List<String> verses;
  final Ear _ear;

  Hearing state = Hearing.ready;

  /// Of each word: whether it was heard so far, or at the end.
  List<bool> words = const [];
  bool get right => state == Hearing.done && words.every((w) => w);

  /// Something was heard.
  bool get heard => _all.trim().isNotEmpty;

  static bool _local = true; // the phone alone, until it shows that it cannot
  static bool _localHears = false; // it has heard words alone, so its silence is a real one
  @visibleForTesting
  static void forget() {
    _local = true;
    _localHears = false;
  }

  /// A session that ends sooner than this without a word did not listen at all.
  static const _tooSoon = Duration(milliseconds: 1500);
  static const _silences = 3, _failures = 3;
  String _kept = '', _now = '';
  int _turn = 0, _empty = 0, _failed = 0;
  bool _gone = false, _asked = false;
  Timer? _wait;
  String get _all => '$_kept $_now';

  void _set(Hearing s) {
    if (_gone) return;
    state = s;
    notifyListeners();
  }

  Future<void> start() async {
    if (state == Hearing.listening || state == Hearing.checking) return;
    _kept = _now = '';
    _empty = _failed = 0;
    _asked = false;
    words = const [];
    final my = ++_turn;
    if (!await _ear.open()) return _set(Hearing.denied);
    if (_gone || my != _turn) return;
    _set(Hearing.listening);
    await _session(my);
  }

  Future<void> _session(int my) async {
    if (_gone || my != _turn) return;
    final local = _local;
    var long = false;
    final clock = Timer(_tooSoon, () => long = true);
    await _ear.listen(
      local: local,
      words: [for (final v in verses.take(100)) plainLetters(v)],
      heard: (said) {
        if (_gone || my != _turn || (state != Hearing.listening && state != Hearing.checking)) return;
        final old = _now.trim(), now = said.trim();
        if (now.isEmpty) return;
        // some phones begin their text again after a breath: what was there before is kept
        if (now.length < old.length * .5 && !plainLetters(old).startsWith(plainLetters(now))) _kept = _all;
        _now = said;
        _failed = _empty = 0;
        if (local) _localHears = true;
        words = compareWords(verses, _all);
        if (state == Hearing.listening && words.every((w) => w)) {
          stop(); // all of it is right: no need to press
        } else {
          notifyListeners();
        }
      },
      ended: (why) {
        clock.cancel();
        if (_gone || my != _turn) return;
        final some = _now.trim().isNotEmpty;
        _kept = _all;
        _now = '';
        if (state == Hearing.checking) return _finish();
        // A phone without its own Arabic answers "nothing was said", at once or after a while, although the child recited.
        // So the phone's normal service listens next, and this is not counted as silence.
        final alone = local && (why != EarStop.done || (!some && !_localHears));
        switch (why) {
          case EarStop.denied:
            return _set(Hearing.denied);
          case _ when alone:
            _local = false;
          case EarStop.offline:
            return heard ? _finish() : _set(Hearing.offline);
          case EarStop.language:
            unawaited(_other(my));
            return;
          case EarStop.done when some || long:
            _empty = some ? 0 : _empty + 1;
            // a long silence: the child has finished or gone away
            if (_empty >= _silences) return _finish();
          case EarStop.done || EarStop.failed:
            if (++_failed >= _failures) return heard ? _finish() : _set(Hearing.failed);
        }
        _wait = Timer(const Duration(milliseconds: 250), () => _session(my));
      },
    );
  }

  /// The phone does not know Saudi Arabic: once, another Arabic that it knows.
  Future<void> _other(int my) async {
    final found = !_asked && await _ear.otherArabic();
    if (_gone || my != _turn) return;
    if (state == Hearing.checking) return _finish();
    _asked = true;
    if (!found) return heard ? _finish() : _set(Hearing.failed);
    await _session(my);
  }

  /// The child has finished. The phone may still send its last words.
  Future<void> stop() async {
    if (state != Hearing.listening) return;
    _set(Hearing.checking);
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 1600), _finish);
    await _ear.stop();
  }

  void _finish() {
    _wait?.cancel();
    if (_gone || state == Hearing.done) return;
    _turn++;
    if (!heard) return _set(Hearing.nothing);
    words = compareWords(verses, _all);
    _set(Hearing.done);
  }

  @override
  void dispose() {
    _gone = true;
    _wait?.cancel();
    if (state == Hearing.listening || state == Hearing.checking) unawaited(_ear.stop());
    super.dispose();
  }
}
