import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'content.dart';

/// Small key-value storage, so tests can run without the device.
abstract class Kv {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class MemoryKv implements Kv {
  final data = <String, String>{};
  @override
  String? read(String key) => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> remove(String key) async => data.remove(key);
}

typedef Json = Map<String, dynamic>;

/// Everything the app remembers. Each child is one record with the same field names as the web
/// app's saved profile, so progress can be carried over later; unknown fields are kept as they are.
class AppStore extends ChangeNotifier {
  AppStore(this._kv, {DateTime Function()? now}) : _now = now ?? DateTime.now {
    _g =
        _json('rabee.app') ??
        {
          'lang': 'ar',
          'pin': null,
          'cur': 1,
          'ids': [1],
        };
    _c = _json('rabee.child.$currentId') ?? _blank();
  }

  final Kv _kv;
  final DateTime Function() _now;
  late Json _g;
  late Json _c;

  static const maxChildren = 3;

  Json? _json(String k) {
    final s = _kv.read(k);
    if (s == null) return null;
    try {
      return jsonDecode(s) as Json;
    } catch (_) {
      return null;
    }
  }

  Json _blank() => {
    'child': {'name': '', 'age': 6, 'gender': 'boy'},
    'surahs': <String, dynamic>{},
    'ay': <String, dynamic>{},
    'log': <String, dynamic>{},
    'sst': <String, dynamic>{},
    'goal': 5,
    'stickers': 0,
  };

  void _save() {
    _kv.write('rabee.app', jsonEncode(_g));
    _kv.write('rabee.child.$currentId', jsonEncode(_c));
    notifyListeners();
  }

  Json _map(Json from, String k) => (from[k] ??= <String, dynamic>{}) as Json;

  // ---- app ----
  String get lang => _g['lang'] as String? ?? 'ar';
  bool get isAr => lang == 'ar';
  String t(String ar, String en) => isAr ? ar : en;
  set lang(String v) {
    _g['lang'] = v;
    _save();
  }

  String? get pin => _g['pin'] as String?;
  set pin(String? v) {
    _g['pin'] = v;
    _save();
  }

  /// The opening dua is heard once a day.
  bool get duaDue => _g['dua'] != today;
  void duaHeard() {
    _g['dua'] = today;
    _save();
  }

  bool get muted => _g['mute'] == true;
  set muted(bool v) {
    _g['mute'] = v;
    _save();
  }

  String num(Object n) {
    final s = '$n';
    if (!isAr) return s;
    return arabicDigits(s);
  }

  // ---- children ----
  int get currentId => (_g['cur'] as int?) ?? 1;
  List<int> get childIds => (_g['ids'] as List).cast<int>();
  String nameOf(int id) => id == currentId ? name : ((_json('rabee.child.$id')?['child'] as Json?)?['name'] as String? ?? '');
  String headOf(int id) {
    final c = id == currentId ? _c : (_json('rabee.child.$id') ?? _blank());
    return 'r/ch-${_look(c)}-h';
  }

  void switchTo(int id) {
    if (!childIds.contains(id) || id == currentId) return;
    _g['cur'] = id;
    _c = _json('rabee.child.$id') ?? _blank();
    _save();
  }

  bool addChild() {
    if (childIds.length >= maxChildren) return false;
    final id = [1, 2, 3].firstWhere((i) => !childIds.contains(i));
    _g['ids'] = [...childIds, id];
    _g['cur'] = id;
    _c = _blank();
    _save();
    return true;
  }

  /// Removes a child that is not open now, with all progress.
  void removeChild(int id) {
    if (id == currentId || !childIds.contains(id)) return;
    _g['ids'] = childIds.where((i) => i != id).toList();
    _kv.remove('rabee.child.$id');
    _save();
  }

  // ---- the open child ----
  Json get _child => _map(_c, 'child');
  String get name => _child['name'] as String? ?? '';
  int get age => (_child['age'] as int?) ?? 6;
  bool get girl => _child['gender'] == 'girl';
  static String _look(Json c) {
    final g = (c['child'] as Json?)?['gender'] == 'girl' ? 'g' : 'b';
    return '$g${(c['ch'] as int?) ?? 1}';
  }

  /// Picture name of the child's character: b1..b4 or g1..g4.
  String get look => _look(_c);
  int get lookNo => (_c['ch'] as int?) ?? 1;

  void setChild({String? name, int? age, bool? girl, int? look}) {
    if (name != null) _child['name'] = name.trim();
    if (age != null) _child['age'] = age;
    if (girl != null) _child['gender'] = girl ? 'girl' : 'boy';
    if (look != null) _c['ch'] = look;
    _save();
  }

  String? get world => _c['theme'] as String?;
  set world(String? v) {
    _c['theme'] = v;
    _save();
  }

  String get reciter => _c['rec'] as String? ?? 'yasser';
  set reciter(String v) {
    _c['rec'] = v;
    _save();
  }

  /// The words of the boy or of the girl.
  String bg(String boy, String forGirl) => girl ? forGirl : boy;

  // ---- days ----
  static String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  String get today => dayKey(_now());
  Json log([String? day]) => _map(_map(_c, 'log'), day ?? today);

  int get goal => (_c['goal'] as int?) ?? 5;
  set goal(int v) {
    _c['goal'] = v.clamp(1, 30);
    _save();
  }

  int get ayahsToday => (_map(_c, 'ay')[today] as int?) ?? 0;

  /// Counts one memorized ayah. True when it completes today's portion for the first time.
  bool countAyah() {
    final ay = _map(_c, 'ay');
    ay[today] = ayahsToday + 1;
    final reached = ayahsToday >= goal && _c['goalDay'] != today;
    if (reached) {
      _c['goalDay'] = today;
      _map(log(), 'g')['w'] = 1;
      _c['stickers'] = stickers + 1;
    }
    _save();
    return reached;
  }

  int get stickers => (_c['stickers'] as int?) ?? 0;

  bool stepDone(String k) => ((log()['g'] as Json?)?[k]) == 1;
  bool get portionDone => stepDone('w') || ayahsToday >= goal;
  bool get playOpen => log()['lk'] != 1 && (log()['open'] == 1 || (portionDone && stepDone('h') && stepDone('a')));
  void openToday(bool open) {
    final l = log();
    open ? l['open'] = 1 : l.remove('open');
    open ? l.remove('lk') : l['lk'] = 1;
    _save();
  }

  int get streak {
    bool done(DateTime d) => (((_map(_c, 'log')[dayKey(d)] as Json?)?['g'] as Json?)?['w']) == 1;
    var d = _now(), n = 0;
    if (!done(d)) d = DateTime(d.year, d.month, d.day - 1);
    while (done(d) && n < 999) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  // ---- surahs ----
  Json? _p(int id) => _map(_c, 'surahs')['$id'] as Json?;
  bool started(int id) => _p(id) != null;
  bool memorized(int id) => _p(id)?['stage'] == 'done';
  bool listened(int id) => _p(id) != null && _p(id)!['stage'] != 'read';
  int ayahOf(int id) => (_p(id)?['ay'] as int?) ?? 0;

  /// Keeps where the child stopped, so the lesson goes on from the same ayah.
  void keepPlace(int id, {required bool heard, int ayah = 0}) {
    if (memorized(id)) return;
    final p = _map(_map(_c, 'surahs'), '$id');
    p['stage'] = heard ? 'rep' : 'read';
    p['ay'] = ayah;
    p['rep'] = 0;
    p['link'] = false;
    _stars(id);
    _save();
  }

  void finishSurah(int id) {
    final p = _map(_map(_c, 'surahs'), '$id');
    p['stage'] = 'done';
    p['done'] = today;
    _c['stickers'] = stickers + 1;
    _stars(id);
    _save();
  }

  void raceWon(int id) {
    _map(_map(_c, 'sst'), '$id')['r'] = 1;
    _map(_c, 'rv')[('$id')] = today;
    _stars(id);
    _save();
  }

  int _stars(int id) {
    final o = _map(_map(_c, 'sst'), '$id');
    final n = (listened(id) ? 1 : 0) + (memorized(id) ? 1 : 0) + (o['r'] == 1 ? 1 : 0);
    if (n > ((o['m'] as int?) ?? 0)) o['m'] = n;
    return (o['m'] as int?) ?? 0;
  }

  int stars(int id) => ((_map(_c, 'sst')['$id'] as Json?)?['m'] as int?) ?? 0;
  int allStars(Content c) => c.surahs.fold(0, (a, s) => a + stars(s.id));
  int memorizedCount(Content c) => c.surahs.where((s) => memorized(s.id)).length;

  /// The surah to go on with: the one in progress, or the first new one.
  Surah? next(Content c) {
    for (final s in c.surahs) {
      if (started(s.id) && !memorized(s.id)) return s;
    }
    for (final s in c.surahs) {
      if (!memorized(s.id)) return s;
    }
    return null;
  }

  // ---- level ----
  static const _levels = [
    ('نجم صغير', 'Little star'),
    ('قارئ نشيط', 'Keen reader'),
    ('حافظ مثابر', 'Steady memorizer'),
    ('فارس النور', 'Knight of light'),
    ('بطل القرآن', 'Quran hero'),
    ('نجم الحفاظ', 'Star of memorizers'),
  ];
  (String, double) level(Content c) {
    final days = _map(_c, 'log').values.where((l) => ((l as Json)['g'] as Json?)?['w'] == 1).length;
    final x = allStars(c) * 10 + stickers * 5 + days * 5, i = (x ~/ 60).clamp(0, _levels.length - 1);
    return (t(_levels[i].$1, _levels[i].$2), (x % 60) / 60);
  }
}

String arabicDigits(String s) => s.replaceAllMapped(RegExp('[0-9]'), (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)));
