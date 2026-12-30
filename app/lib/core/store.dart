import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'album.dart';
import 'content.dart';
import 'ramadan.dart';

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

  /// The parents go without a code; kept as in the web app. Null: not asked yet.
  void pinOff() => pin = 'off';
  bool get asksPin => pin != null && pin != 'off';

  /// A parent agreed to the microphone for checking a recitation.
  bool get mic => _g['mic'] == true;
  set mic(bool v) {
    _g['mic'] = v;
    _save();
  }

  /// The parent who uses the app: role (father, mother or guardian), name and a picture from the app's own drawings.
  /// It stays on the phone like everything else.
  String? get parentRole => _map(_g, 'parent')['role'] as String?;
  String get parentName => _map(_g, 'parent')['name'] as String? ?? '';
  String get parentPic => _map(_g, 'parent')['pic'] as String? ?? 'rt-family';
  void setParent({String? role, String? name, String? pic}) {
    final p = _map(_g, 'parent');
    if (role != null) p['role'] = role;
    if (name != null) p['name'] = name.trim();
    if (pic != null) p['pic'] = pic;
    _save();
  }

  /// Reads something of any child without changing who is playing.
  T ofChild<T>(int id, T Function() read) {
    if (id == currentId) return read();
    final keep = _c;
    _c = _json('rabee.child.$id') ?? _blank();
    try {
      return read();
    } finally {
      _c = keep;
    }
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

  /// Minutes after midnight for the daily reminder, or null.
  int? get reminder => _g['rem'] as int?;
  set reminder(int? v) {
    _g['rem'] = v;
    _save();
  }

  /// Digits are always 0123456789, in Arabic too; only the ayah ends of the Quran text keep theirs.
  String num(Object n) => '$n';

  /// "3 / 10", in this order also inside Arabic text.
  String of(int a, int b) => isAr ? '\u2066$a / $b\u2069' : '$a / $b';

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

  void _step(String k) => _map(log(), 'g')[k] = 1;

  /// The child says that today's portion is memorized. The ayahs of the day stay as they were counted.
  /// True the first time today, when it brings a sticker.
  bool finishPortion() {
    final first = _c['goalDay'] != today;
    _step('w');
    if (first) {
      _c['goalDay'] = today;
      _c['stickers'] = stickers + 1;
    }
    _save();
    return first;
  }

  // ---- hadith, adhkar, stories ----
  int get hour => _now().hour;
  bool get evening => hour >= 16;

  bool hadithKnown(int i) => _map(_c, 'naw')['$i'] == 1;

  /// Today's hadith: the first that is not learned yet, then they come back in turn.
  int hadithNow(int count) {
    for (var i = 0; i < count; i++) {
      if (!hadithKnown(i)) return i;
    }
    return dayNumber % count;
  }

  void hadithLearned(int i) {
    _map(_c, 'naw')['$i'] = 1;
    _map(_c, 'nq')['$i'] = 1;
    log()['hd'] = 1;
    _step('h');
    _save();
  }

  static const adhkarADay = 5;
  int dhikrSaid(String id) => (_map(log(), 'adh')[id] as int?) ?? 0;
  bool dhikrDone(Dhikr d) => dhikrSaid(d.id) >= d.need;
  int adhkarDone(Content c) => [...c.morning, ...c.evening, ...c.tasbih].where(dhikrDone).length;

  /// Counts one saying. True when it completes the five of the day for the first time.
  bool sayDhikr(Dhikr d, Content c) {
    _map(log(), 'adh')[d.id] = dhikrSaid(d.id) + 1;
    final reached = !stepDone('a') && adhkarDone(c) >= adhkarADay;
    if (reached) _step('a');
    _save();
    return reached;
  }

  bool storyRead(int i) => _map(_c, 'st')['$i'] == 1;
  bool meaningRead(int surah) => _map(_c, 'tf')['$surah'] == 1;
  void readMeaning(int surah) {
    _map(_c, 'tf')['$surah'] = 1;
    _save();
  }

  bool companionRead(int i) => _map(_c, 'cs')['$i'] == 1;
  void readStory(int i) {
    _map(_c, 'st')['$i'] = 1;
    _save();
  }

  void readCompanion(int i) {
    _map(_c, 'cs')['$i'] = 1;
    _save();
  }

  // ---- my day: six lists of pictures, one for each time of the day ----
  /// Today's plan. A child who planned an earlier day goes on with that plan.
  List<List<String>>? get plan {
    final rt = _map(_c, 'rt');
    List<List<String>>? read(String? d) {
      final p = (rt[d] as List?)?.map((s) => (s as List).cast<String>()).toList();
      return p != null && p.length == 6 && p.any((s) => s.isNotEmpty) ? p : null;
    }

    final own = read(today);
    if (own != null) return own;
    final days = rt.keys.where((d) => d.compareTo(today) < 0 && read(d) != null).toList()..sort();
    return days.isEmpty ? null : read(days.last);
  }

  set plan(List<List<String>>? p) {
    final rt = _map(_c, 'rt');
    rt[today] = [
      for (final s in p ?? List.filled(6, const <String>[])) [...s],
    ];
    for (final d in (rt.keys.toList()..sort()).reversed.skip(62)) {
      rt.remove(d);
    }
    _save();
  }

  /// Habits that the web app has always kept under these numbers.
  static const _habitIds = {'quran': 'd0', 'help': 'd1', 'bed': 'd2', 'teeth': 'd3', 'story': 'd4', 'sdua': 'k_dua'};
  static const _habits = {'breakfast', 'clothes', 'bag', 'homework', 'ball', 'plant', 'water', 'toys', 'bath', 'sleep'};
  static String? habitId(String key) => _habitIds[key] ?? (_habits.contains(key) ? 'k_$key' : null);

  bool habitOn(String id, [String? day]) {
    final v = _map(log(day), 'c')[id];
    return v == true || v == 1;
  }

  void setHabit(String id, bool on, [String? day]) {
    _map(log(day), 'c')[id] = on;
    _save();
  }

  bool prayed(int i, [String? day]) => ((log(day)['p'] as List?)?.elementAtOrNull(i)) == 1;
  void setPrayed(int i, bool on, [String? day]) {
    final p = [for (var k = 0; k < 5; k++) prayed(k, day) ? 1 : 0];
    p[i] = on ? 1 : 0;
    log(day)['p'] = p;
    _save();
  }

  bool _twice(String key) => (plan ?? const []).where((s) => s.contains(key)).length > 1;

  /// A tick is kept where the app always kept it: with the prayers, with the habits, or in the day's own list.
  bool ticked(int slot, String key) {
    if (key == 'pray' && slot > 0) return prayed(slot - 1);
    if (key == 'adh' && stepDone('a')) return true;
    if (key.startsWith('@')) return habitOn(key.substring(1));
    final h = habitId(key);
    if (h != null && !_twice(key)) return habitOn(h);
    return _map(log(), 'rt')['$slot$key'] == 1;
  }

  void tick(int slot, String key, bool on) {
    if (key == 'pray' && slot > 0) return setPrayed(slot - 1, on);
    if (key.startsWith('@')) return setHabit(key.substring(1), on);
    final h = habitId(key);
    if (h != null && !_twice(key)) return setHabit(h, on);
    final rt = _map(log(), 'rt');
    rt['$slot$key'] = on ? 1 : 0;
    if (h != null) _map(log(), 'c')[h] = [for (var i = 0; i < 6; i++) rt['$i$key'] == 1].any((x) => x);
    _save();
  }

  /// Everything planned for today was done.
  void dayFinished() {
    log()['rtw'] = 1;
    _save();
  }

  // ---- things of the child's own: a name and a picture, `p:hb-story` or `sk:star`, or any emoji ----
  List<Json> get _custom => ((_c['custom'] ??= <dynamic>[]) as List).cast<Json>();
  static const _known = {'d0', 'd1', 'd2', 'd3', 'd4'};
  Json? _own(String id) => _custom.where((h) => h['id'] == id).firstOrNull;
  String? ownName(String id) => _own(id)?['name'] as String?;
  String ownPicture(String id) => _own(id)?['e'] as String? ?? 'sk:star';

  /// Own things, without the habits that the app knows.
  List<String> get ownIds => [
    for (final h in _custom)
      if (!_known.contains(h['id']) && !'${h['id']}'.startsWith('k_')) '${h['id']}',
  ];
  String addOwn(String name, String picture, {int slot = 0}) {
    final id = _newId('h', [for (final h in _custom) h['id']]);
    _custom.add({
      'id': id,
      'name': name.trim(),
      'e': picture,
      't': const ['am', 'am', 'pm', 'pm', 'nt', 'nt'][slot],
    });
    _save();
    return id;
  }

  String _newId(String letter, List<Object?> taken) {
    var n = _now().millisecondsSinceEpoch;
    while (taken.contains('$letter$n')) {
      n++;
    }
    return '$letter$n';
  }

  // ---- a goal to keep for some days ----
  List<Json> get _goals => ((_c['fg'] ??= <dynamic>[]) as List).cast<Json>();

  /// The goals that go on now, at most three.
  static const maxGoals = 3;
  List<Goal> get goals => [
    for (final g in _goals)
      if (g['x'] != 1) Goal._(g, today),
  ];
  void addGoal(String name, String picture, int days) {
    if (goals.length >= maxGoals) return;
    _goals.add({
      'id': _newId('g', [for (final g in _goals) g['id']]),
      'n': name.trim(),
      'e': picture,
      'd': days,
      's': today,
      'k': <String, dynamic>{},
    });
    _save();
  }

  /// Marks a day of a goal, today or one that was forgotten. True when it completes the goal.
  bool markGoal(Goal g, int day) {
    if (day > g.at) return false;
    final k = _map(g._g, 'k'), d = g.dateOf(day);
    k.containsKey(d) ? k.remove(d) : k[d] = 1;
    _save();
    return k.containsKey(d) && g.complete;
  }

  void setPrize(Goal g, String prize) {
    prize.trim().isEmpty ? g._g.remove('prize') : g._g['prize'] = prize.trim();
    _save();
  }

  void endGoal(Goal g, {bool again = false}) {
    g._g['x'] = 1;
    if (again) {
      addGoal(g.name, g.picture, g.days);
      if (g.prize != null) _goals.last['prize'] = g.prize;
    }
    _save();
  }

  // ---- one reward a week, chosen by the child from the parents' list ----
  List<String> get rewards =>
      (_c['rewards'] as List?)?.cast<String>() ??
      [t('نزهة مع الوالدين', 'A trip with my parents'), t('لعبة من اختيارك', 'A game of your choice'), t('قصة قبل النوم', 'A bedtime story')];
  set rewards(List<String> l) {
    _c['rewards'] = [...l];
    _save();
  }

  /// The reward of this week, once it is chosen.
  String? get reward => _c['rewW'] == week.first ? _c['rewP'] as String? : null;

  /// Chosen, and the parents did not give it yet.
  String? get rewardWaits => _c['pending'] as String?;
  bool get rewardDue => age > 4 && _c['rewW'] != week.first && rewards.isNotEmpty && (portionDone || stepDone('h') || stepDone('a'));
  void chooseReward(String r) {
    _c['pending'] = _c['rewP'] = r;
    _c['rewW'] = week.first;
    _save();
  }

  void rewardGiven() {
    _c['pending'] = null;
    _save();
  }

  /// The days of this week, from Sunday.
  List<String> get week => weekAt(0);

  /// The days of the week that many weeks ago.
  List<String> weekAt(int ago) {
    final n = _now(), from = n.weekday % 7;
    return [for (var i = 0; i < 7; i++) dayKey(DateTime(n.year, n.month, n.day - from + i - 7 * ago))];
  }

  // ---- the weekly chart ----
  /// How many circles of the weekly chart bring the reward.
  int get weekGoal => (_c['wg'] as int?) ?? 40;
  set weekGoal(int v) {
    _c['wg'] = v;
    _save();
  }

  /// The goal is celebrated once a week, and the reward then waits for the parents.
  bool weekWon() {
    if (_map(_c, 'wd')[week.first] == 1) return false;
    _map(_c, 'wd')[week.first] = 1;
    if (reward == null && rewards.isNotEmpty) {
      chooseReward(rewards.first);
    } else {
      _save();
    }
    return true;
  }

  /// Rows of the weekly chart that the parents hid; what was done stays saved.
  bool habitHidden(String id) => (_c['hh'] as List?)?.contains(id) ?? false;
  void hideHabit(String id, bool hide) {
    _c['hh'] = [...?(_c['hh'] as List?)?.where((x) => x != id), if (hide) id];
    _save();
  }

  // ---- Ramadan, Eid and the prayer ----
  Ramadan get ramadan => Ramadan.of(today, moved: _moved);
  int _moved(String key, String what) => ((_map(_c, 'rm')[key] as Json?)?[what] as int?) ?? 0;

  /// The new moon can move Ramadan by a day; a parent sets it.
  void moveRamadan(String key, {int? first, int? length}) {
    final m = _map(_map(_c, 'rm'), key);
    m['s'] = (first ?? _moved(key, 's')).clamp(-2, 2);
    m['l'] = (length ?? _moved(key, 'l')).clamp(-1, 1);
    _save();
  }

  int ramadanMoved(String key) => _moved(key, 's');

  /// How long the child fasted: 0 not, 1 until noon, 2 until Asr, 3 the whole day.
  int fasted(String day) {
    final l = _map(_c, 'log')[day] as Json?;
    return (l?['fl'] as int?) ?? (l?['fast'] == 1 ? 3 : 0);
  }

  void setFasted(String day, int v) {
    log(day)['fl'] = v;
    log(day)['fast'] = v == 3 ? 1 : 0;
    _save();
  }

  bool rmDone(String key) => _map(log(), 'rm')[key] == 1;
  void setRm(String key, bool on) {
    _map(log(), 'rm')[key] = on ? 1 : 0;
    key == 'fajr' ? setPrayed(0, on) : _save();
  }

  // ---- after the prayer, Friday, the names of Allah: same fields as the web app ----
  Json get _after => _map(log(), 'ap');

  /// How many times today all of them were said.
  int get afterRounds => _after['d'] as int? ?? 0;
  int afterSaid(String id) => _map(_after, 'n')[id] as int? ?? 0;

  /// Says one once more. True when it was the last of [all]: the round is counted and starts anew.
  bool sayAfter(AfterDhikr d, List<AfterDhikr> all) {
    final n = _map(_after, 'n');
    n[d.id] = min(d.times, afterSaid(d.id) + 1);
    final done = all.every((x) => afterSaid(x.id) >= x.times);
    if (done) {
      _after['d'] = min(5, afterRounds + 1);
      _after['n'] = <String, dynamic>{};
    }
    _save();
    return done;
  }

  /// Whether to offer them now that a prayer was ticked: when several are ticked one after the other, once.
  bool offerAfter() {
    final n = _now();
    if (_offered != null && n.difference(_offered!).inMinutes < 20) return false;
    _offered = n;
    return true;
  }

  DateTime? _offered;

  /// Days until Friday; 0 on Friday.
  int get daysToFriday => (8 - dayNumber % 7) % 7;
  bool get isFriday => daysToFriday == 0;
  bool fridayDone(String key) => _map(log(), 'fr')[key] == 1;
  void setFriday(String key, bool on) {
    on ? _map(log(), 'fr')[key] = 1 : _map(log(), 'fr').remove(key);
    _save();
  }

  /// The names of Allah the child has opened.
  bool nameSeen(int i) => (_c['nms'] as Map?)?['$i'] == 1;
  int get namesSeen => (_c['nms'] as Map?)?.length ?? 0;
  void seeName(int i) {
    if (nameSeen(i)) return;
    _map(_c, 'nms')['$i'] = 1;
    _save();
  }

  bool get knowsPrayer => _c['sl'] == 1;
  void prayerLearned() {
    _c['sl'] = 1;
    _save();
  }

  // ---- the girls' room (rules in room.dart) ----
  /// The girls' room and the boys' are kept apart, as in the web app.
  Json get roomData => _map(_c, girl ? 'room' : 'broom');
  void saveRoom() => _save();
  int get dayNumber => DateTime.utc(_now().year, _now().month, _now().day).millisecondsSinceEpoch ~/ 86400000;

  // ---- levels of the games ----
  Json _lv(String id) => _map(_map(_c, 'glv'), id);

  /// How many levels of a game are open, 1 to 10.
  int levelsOpen(String id) => ((_lv(id)['u'] as int?) ?? 1).clamp(1, 10);
  int levelStars(String id, int level) => (_map(_lv(id), 's')['$level'] as int?) ?? 0;
  int gameStars(String id) => [for (var i = 0; i < 10; i++) levelStars(id, i)].fold(0, (a, b) => a + b);
  void levelDone(String id, int level, int stars) {
    final l = _lv(id);
    if (stars > levelStars(id, level)) _map(l, 's')['$level'] = stars;
    if (level + 2 > levelsOpen(id)) l['u'] = (level + 2).clamp(1, 10);
    l['u'] ??= 1;
    _save();
  }

  /// What the child learns in the letter games: a key of [topics].
  String? get topic => _c['topic'] as String?;
  set topic(String? v) {
    _c['topic'] = v;
    _save();
  }

  // ---- time for play and stories ----
  /// Minutes a day for games, drawing and stories; 0 is no limit. Quran, hadith, adhkar and habits never count.
  int get limit => (_c['limit'] as int?) ?? 0;
  set limit(int v) {
    _c['limit'] = v;
    _save();
  }

  /// Which sections count as screen time: 'games', 'draw' and 'stories' unless a parent took one out.
  bool counts(String section) => !((_c['sc'] as List?)?.contains(section) ?? false);
  void setCounts(String section, bool on) {
    _c['sc'] = [...?(_c['sc'] as List?)?.where((x) => x != section), if (!on) section];
    _save();
  }

  /// Seconds with the app open, and with each surah's lesson. Kept without redrawing the screen.
  void spent(int seconds, {int? surah}) {
    final m = surah == null ? _map(_c, 'us') : _map(_c, 'ms'), k = surah == null ? today : '$surah';
    m[k] = ((m[k] as int?) ?? 0) + seconds;
    _kv.write('rabee.child.$currentId', jsonEncode(_c));
  }

  int spentOn(String day) => (_map(_c, 'us')[day] as int?) ?? 0;
  int spentWith(int surah) => (_map(_c, 'ms')['$surah'] as int?) ?? 0;

  int get usedToday => (_map(_c, 'cu')[today] as int?) ?? 0;
  bool get timeUp => limit > 0 && usedToday >= (limit + ((_map(_c, 'extra')[today] as int?) ?? 0)) * 60;
  void moreTime(int minutes) {
    final x = _map(_c, 'extra');
    x[today] = ((x[today] as int?) ?? 0) + usedToday ~/ 60 - limit - ((x[today] as int?) ?? 0) + minutes;
    _save();
  }

  void used(int seconds) {
    _map(_c, 'cu')[today] = usedToday + seconds;
    _save();
  }

  // ---- the parents' report ----
  int ayahsOn(String day) => (_map(_c, 'ay')[day] as int?) ?? 0;
  bool _did(String day, String step) => ((_map(_c, 'log')[day] as Json?)?['g'] as Json?)?[step] == 1;

  /// This week in numbers: ayahs, days with the whole portion, hadiths, adhkar days and prayers.
  ({int ayahs, int portions, int hadiths, int adhkar, int prayers}) get weekReport => (
    ayahs: week.fold(0, (a, d) => a + ayahsOn(d)),
    portions: week.where((d) => _did(d, 'w')).length,
    hadiths: week.where((d) => _did(d, 'h')).length,
    adhkar: week.where((d) => _did(d, 'a')).length,
    prayers: [
      for (final d in week)
        for (var i = 0; i < 5; i++)
          if (((_map(_c, 'log')[d] as Json?)?['p'] as List?)?.elementAtOrNull(i) == 1) 1,
    ].length,
  );

  int get stickers => (_c['stickers'] as int?) ?? 0;

  // ---- the sticker album: the fields of the web app ----
  // stk = the stickers in order: {i picture, n name, d day, in 1 stuck, f 1 added by the child}; bkc = the paper of each
  // page; scn = {scene: [[picture, x, y, size, turned]]}.

  /// The first book of this app gave each earned sticker the next of these pictures and kept only its place ('stBook').
  static const _firstBook = [
    'sk-star',
    'dy-rab',
    'dy-lantern',
    'sk-butterfly',
    'g/panda',
    'ho-flower',
    'sk-sun',
    'ui-funk',
    'g/strawberry',
    'dy-crescent', //
    'dy-teddy',
    'g/balloon',
    'sk-moon',
    'g/cat',
    'ho-cake',
    'dy-house',
    'ho-star',
    'sk-heart',
    'g/cone',
    'dy-plant', //
    'ho-jelly',
    'dy-dates',
    'sk-flower',
    'ui-gift',
    'g/grapes',
    'ho-ring',
    'dy-pot',
    'ui-medal',
    'ho-heart',
    'dy-rab-joy', //
  ];

  /// Pictures of old stickers of the web app, which kept only the world.
  static const _worlds = {
    'football': 'hb-ball',
    'moon': 'sk-moon',
    'heart': 'sk-heart',
    'star': 'sk-star',
    'garden': 'sk-flower',
    'space': 'ty-rocket',
    'beads': 'ui-medal',
  };

  /// Every earned sticker has its record. Those that were in the first book stay in the album with their pictures.
  List _stk() {
    var l = _c['stk'] as List?;
    if (l == null) {
      final was = _c['stBook'] as Json? ?? const {};
      l = _c['stk'] = <dynamic>[
        for (var n = 0; n < stickers; n++)
          <String, dynamic>{
            'c': n,
            if (was.containsKey('$n')) ...{'i': _firstBook[n % _firstBook.length], 'in': 1},
          },
      ];
    }
    for (var n = l.where((e) => e['f'] != 1).length; n < stickers; n++) {
      l.add(<String, dynamic>{'c': l.length});
    }
    return l;
  }

  static bool _isIn(dynamic e) => e['in'] == 1 || e['in'] == true;
  List _inAlbum() => _stk().where(_isIn).toList();

  List<AlbumSticker> get album => [
    for (final e in _inAlbum()) (picture: e['i'] as String? ?? _worlds[e['t']] ?? 'sk-star', name: e['n'] as String?, day: e['d'] as String?, own: e['f'] == 1),
  ];

  /// Earned stickers that wait for the name of an achievement and a picture.
  int get stickersToPlace => _stk().where((e) => !_isIn(e)).length;
  bool get stickersWait => stickersToPlace > 0;

  /// Uses a waiting sticker first; with none, the child adds one freely. Gives its place in the album.
  int addSticker(String picture, String name) {
    final l = _stk(), i = l.indexWhere((e) => !_isIn(e));
    final Json e = i < 0 ? <String, dynamic>{'f': 1} : l.removeAt(i) as Json;
    l.add(
      e
        ..['in'] = 1
        ..['i'] = picture
        ..['n'] = name.trim()
        ..['d'] = today,
    );
    _save();
    return _inAlbum().length - 1;
  }

  void changeSticker(int at, String picture) {
    _inAlbum()[at]['i'] = picture;
    _save();
  }

  /// Only one that the child added can be taken away: an earned one stays.
  void removeSticker(int at) {
    final e = _inAlbum()[at];
    if (e['f'] != 1) return;
    _stk().removeWhere((x) => identical(x, e));
    _save();
  }

  int paperOf(int page) => ((_c['bkc'] as List?)?.elementAtOrNull(page) as int?) ?? page;
  void nextPaper(int page, int of) {
    final l = _c['bkc'] = [...?_c['bkc'] as List?];
    for (var i = l.length; i <= page; i++) {
      l.add(i);
    }
    l[page] = ((l[page] as int? ?? page) + 1) % of;
    _save();
  }

  List<Stuck> scene(String id) => [...?((_c['scn'] as Json?)?[id] as List?)?.map(Stuck.read).nonNulls];
  void setScene(String id, List<Stuck> l) {
    _map(_c, 'scn')[id] = [for (final x in l) x.record];
    _save();
  }

  bool stepDone(String k) => ((log()['g'] as Json?)?[k]) == 1;
  bool get portionDone => stepDone('w') || ayahsToday >= goal;
  bool get stepsDone => portionDone && stepDone('h') && stepDone('a');

  /// A parent closed the games after the steps were done. (An earlier version wrote 1 here even before the
  /// steps were done, and the games then stayed closed the whole day: 1 no longer counts.)
  bool get closedByParent => log()['lk'] == 2;
  bool get playOpen => !closedByParent && (log()['open'] == 1 || stepsDone);
  void openToday(bool open) {
    final l = log();
    open ? l['open'] = 1 : l.remove('open');
    open || !stepsDone ? l.remove('lk') : l['lk'] = 2;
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
    _c['last'] = {'id': id, 'ay': ayah, 'd': today};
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

  /// The surah of the last lesson that is not memorized yet, to go on with.
  Surah? place(Content c) {
    bool open(Surah s) => started(s.id) && !memorized(s.id);
    final last = (_c['last'] as Json?)?['id'];
    return c.surahs.where((s) => s.id == last && open(s)).firstOrNull ?? c.surahs.where(open).firstOrNull;
  }

  /// The surah that was memorized last, to go over it. Of the same day, the last on the road.
  Surah? lastMemorized(Content c) {
    Surah? out;
    String day(Surah s) => '${_p(s.id)!['done'] ?? ''}';
    for (final s in c.surahs) {
      if (memorized(s.id) && (out == null || day(s).compareTo(day(out)) >= 0)) out = s;
    }
    return out;
  }

  /// 'rv' also held an old choice of the river game's sound (m, su, r). It is not read any more.
  bool reviewed(int id) => _map(_c, 'rv')['$id'] == today;
  void review(int id) {
    if (!memorized(id)) return;
    _map(_c, 'rv')['$id'] = today;
    _save();
  }

  /// The third star: the whole surah said from memory. The field is the one of the old verse race.
  void thirdStar(int id) {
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
    final now = place(c);
    if (now != null) return now;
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

/// One thing to keep doing for 7, 14, 21 or 30 days. The record has the fields of the web app: id, n(ame), e (picture),
/// d(ays), s(tart), k (the days that were done), and the prize from the parents.
class Goal {
  Goal._(this._g, this._today);
  final Json _g;
  final String _today;
  static DateTime _utc(String d) => DateTime.parse('${d}T00:00:00Z');

  String get id => '${_g['id']}';
  String get name => _g['n'] as String? ?? '';
  String get picture => _g['e'] as String? ?? 'sk:star';
  int get days => (_g['d'] as int?) ?? 7;
  String? get prize => _g['prize'] as String?;

  /// Today among the days of the goal, from 0. After its end it is more than the last one.
  int get at => _utc(_today).difference(_utc(_g['s'] as String)).inDays;
  String dateOf(int day) => AppStore.dayKey(_utc(_g['s'] as String).add(Duration(days: day)));
  bool did(int day) => ((_g['k'] as Json?) ?? const {}).containsKey(dateOf(day));
  int get done => [
    for (var i = 0; i < days; i++)
      if (did(i)) i,
  ].length;
  bool get complete => done >= days;
  bool get ended => at >= days;
}

/// Only for the numbers at the end of an ayah.
String arabicDigits(String s) => s.replaceAllMapped(RegExp('[0-9]'), (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)));
