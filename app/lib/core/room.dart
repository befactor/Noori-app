import 'clothes.dart';
import 'content.dart' show Json;
import 'store.dart';

/// Rules of "My room": what goes with what, how the pictures stack, and what was done today.
/// The outfit is kind -> number, for example {'d': '2', 'h': '4'}, saved like in the web app.
typedef Outfit = Map<String, String>;

const _full = 'duwpy';

/// From back to front, over the girl.
const _order = ['k', 'b', 'd', 'u', 'y', 'w', 'p', 'a', 'n', 'o', 'c', 'r', 'h', 'f', 't', 'e', 'l', 'g'];

/// Pieces that open one by one, each after a day's activity.
const roomGifts = ['d9', 't3', 'o3', 'l2', 's6', 'r6', 'd8', 'k6', 'f1', 'g3', 'h9', 'y3', 'd7', 'b6', 't1'];

String pieceName(String id, bool ar) {
  final x = clothes[id[0]]![int.parse(id.substring(1)) - 1];
  return ar ? x.$1 : x.$2;
}

bool dressed(Outfit o) => o['d'] != null || o['u'] != null || (o['b'] != null && o['k'] != null);

/// Puts a piece on, and takes off what does not go with it.
void putOn(Outfit o, String id) {
  final k = id[0];
  void off(String ks) => ks.split('').forEach(o.remove);
  if (_full.contains(k)) {
    off('$_full${'bka'}');
    if ('pwy'.contains(k)) off('oftl');
    if (k == 'p' || k == 'w') off('hren');
    if (k == 'w') off('sgc');
  }
  if ('bk'.contains(k)) off(_full);
  if (k == 'h') off('re');
  if (k == 'r') off('h');
  if ('hrneoftl'.contains(k)) off('pw');
  if ('of'.contains(k)) off('y');
  if (k == 'o') off('a');
  if (k == 'a') off('o');
  if (k == 'e' && o['r'] == null) {
    off('h');
    o['r'] = '1';
  }
  o[k] = id.substring(1);
}

/// One picture of the stack. [cut] hides the lower end of trousers, for boots.
typedef Layer = (String picture, bool cut);

/// Everything she wears, from back to front. 'girl' stands for the girl herself.
List<Layer> layersOf(Outfit o) {
  bool any(String ks) => ks.split('').any((k) => o[k] != null);
  final k0 = !any('kduwpy'), b0 = !any('bduwpy'), r0 = !any('hpw');
  final trousers = k0
      ? 'k0'
      : o['u'] == '2'
      ? 'u2'
      : o['y'] != null && o['y'] != '3'
      ? 'y${o['y']}'
      : null;
  final boots = (o['s'] == '5' || o['s'] == '6') && trousers != null;
  final shoes = 's${o['s'] ?? '0'}';
  List<Layer> one(String id) => boots && id == trousers ? [(id, true), (shoes, false)] : [(id, false)];
  return [
    if (!boots) (shoes, false),
    ('girl', false),
    if (k0) ...one('k0'),
    if (r0) ('r0', false),
    for (final k in _order) ...[if (o[k] != null) ...one('$k${o[k]}'), if (k == 'b' && b0) ('b0', false)],
  ];
}

/// The daily activities in turn: key, Arabic, English, picture.
const roomPlays = [
  ('comb', 'أمشط شعرها', 'Comb her hair', 'r/dy-hairbrush'),
  ('wash', 'نغسل الملابس', 'Wash the clothes', 'r/dy-washer'),
  ('sky', 'ملابس الطقس', 'Dress for the weather', 'r/dy-sun'),
  ('gift', 'هدية لجدتي', 'A gift for grandma', 'r/ui-gift'),
  ('tea', 'شاي لجدتي', 'Tea for grandma', 'r/dy-pot'),
  ('rab', 'أرنبي الصغير', 'My little rabbit', 'r/dy-rab'),
  ('deco', 'أزين غرفتي', 'Decorate my room', 'r/dy-lantern'),
];

const roomHobbies = [
  ('sew', 'الخياطة', 'Sewing', 'r/rt-sew'),
  ('read', 'القراءة', 'Reading', 'r/hb-story'),
  ('cook', 'الطبخ', 'Cooking', 'r/rt-cook'),
  ('plant', 'الزراعة', 'Planting', 'r/rt-garden'),
  ('swim', 'السباحة', 'Swimming', 'r/rt-swim'),
];

const roomPrayers = [('صلاة الفجر', 'Fajr', 2), ('صلاة الظهر', 'Dhuhr', 4), ('صلاة العصر', 'Asr', 4), ('صلاة المغرب', 'Maghrib', 3), ('صلاة العشاء', 'Isha', 4)];

/// Name, foods, drink, picture.
const roomMeals = [
  ('الفطور', 'Breakfast', ['r/dy-egg', 'r/dy-manousheh', 'r/dy-cheese', 'r/dy-yoghurt', 'g/banana'], 'r/dy-milk', 'r/hb-breakfast'),
  ('الغداء', 'Lunch', ['r/rt-lunch', 'r/dy-salad', 'r/dy-yoghurt', 'g/orange'], 'r/dy-water', 'r/rt-lunch'),
  ('وجبة خفيفة', 'Snack', ['g/apple', 'g/strawberry', 'r/dy-sandwich', 'g/grapes', 'r/dy-maamoul'], 'r/dy-juice', 'g/apple'),
  ('العشاء', 'Dinner', ['r/rt-dinner', 'r/dy-cheese', 'r/dy-dates', 'r/dy-sandwich'], 'r/dy-water', 'r/rt-dinner'),
];

/// What a child's room remembers. Nothing is taken away for a day that was missed.
class Room {
  Room(this._store);
  final AppStore _store;
  Json get _r => _store.roomData;

  Outfit get on => {for (final e in (_r['on'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'};
  set on(Outfit o) {
    _r['on'] = {...o};
    _store.saveRoom();
  }

  void wear(String id) {
    final o = on;
    putOn(o, id);
    on = o;
  }

  /// Touching a piece she wears takes it off.
  bool toggle(String id) {
    final o = on;
    final worn = o[id[0]] == id.substring(1);
    worn ? o.remove(id[0]) : putOn(o, id);
    on = o;
    return !worn;
  }

  int get opened => (_r['gf'] as int?) ?? 0;
  bool open(String id) {
    final i = roomGifts.indexOf(id);
    return i < 0 || i < opened;
  }

  bool get giftDue => opened < roomGifts.length && _r['gd'] != _store.today;
  String takeGift() {
    final id = roomGifts[opened];
    _r['gf'] = opened + 1;
    _r['gd'] = _store.today;
    _store.saveRoom();
    return id;
  }

  Map<String, dynamic> get _did {
    final d = _r['did'] as Map?;
    if (d == null || d['d'] != _store.today) _r['did'] = {'d': _store.today, 'l': <String, dynamic>{}};
    return (_r['did'] as Map)['l'] as Map<String, dynamic>;
  }

  bool did(String k) => _did[k] == 1;
  void mark(String k) {
    _did[k] = 1;
    _r['n_$k'] = times(k) + 1;
    _store.saveRoom();
  }

  /// How often this was played before, so that it is a little different each time.
  int times(String k) => (_r['n_$k'] as int?) ?? 0;

  /// The day's own activity comes back after a week.
  (String, String, String, String) get todayPlay => roomPlays[_store.dayNumber % 7];

  List<(String, double, double)> get decor => [
    for (final d in (_r['dec'] as List? ?? const [])) ('${(d as List)[0]}', (d[1] as num).toDouble(), (d[2] as num).toDouble()),
  ];
  set decor(List<(String, double, double)> l) {
    _r['dec'] = [
      for (final d in l) [d.$1, d.$2.round(), d.$3.round()],
    ];
    _store.saveRoom();
  }

  /// The last twelve photos: outfit and time of the day.
  List<(Outfit, int)> get album => [
    for (final a in (_r['alb'] as List? ?? const [])) ({for (final e in ((a as Map)['o'] as Map).entries) '${e.key}': '${e.value}'}, a['t'] as int),
  ];
  void photo(int time) {
    final l = [...album, (on, time)];
    _r['alb'] = [
      for (final a in l.skip(l.length > 12 ? l.length - 12 : 0)) {'o': a.$1, 't': a.$2},
    ];
    _store.saveRoom();
  }

  List<int> get garden => [for (final x in (_r['garden'] as List? ?? const [])) x is int ? x : 0];
  void grow(int kind) {
    final l = [...garden, kind];
    _r['garden'] = l.skip(l.length > 24 ? l.length - 24 : 0).toList();
    _store.saveRoom();
  }
}
