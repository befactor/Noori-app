import '../widgets/decor.dart';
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
  if (id[0] == 'B') {
    final y = boyClothes[id[1]]![int.parse(id.substring(2))]!;
    return ar ? y.$1 : y.$2;
  }
  final x = clothes[id[0]]![int.parse(id.substring(1)) - 1];
  return ar ? x.$1 : x.$2;
}

bool dressed(Outfit o) => o['d'] != null || o['u'] != null || (o['b'] != null && o['k'] != null);

/// A top brings its own skirt, and a skirt its own top where there is none.
const _skirtFor = ['4', '2', '1', '9', '3', '6', '7', '8', '9', '10'], _topFor = ['3', '2', '5', '1', '7', '6', '7', '8', '9', '10'];

/// Tops that go under the skirt.
const _tucked = {'7', '8', '10'};

/// Ready sets, matched from head to foot.
const roomSets = <(Outfit, String, String)>[
  ({'b': '7', 'k': '7', 'h': '7', 's': '2'}, 'طقم الورد', 'Rose set'),
  ({'b': '8', 'k': '8', 'h': '1', 's': '1', 'g': '2'}, 'طقم الأقحوان', 'Daisy set'),
  ({'b': '9', 'k': '9', 'h': '4', 's': '2'}, 'طقم الفراشات', 'Butterfly set'),
  ({'b': '10', 'k': '10', 'h': '5', 's': '4'}, 'طقم الهلال', 'Crescent set'),
  ({'b': '2', 'k': '2', 'h': '2', 's': '2'}, 'طقم الفراولة', 'Strawberry set'),
  ({'b': '1', 'k': '4', 'h': '7', 's': '1'}, 'طقم الربيع', 'Spring set'),
  ({'b': '5', 'k': '3', 'h': '6', 's': '1'}, 'طقم النجمة', 'Star set'),
  ({'b': '6', 'k': '6', 'h': '8', 's': '3'}, 'طقم الحديقة', 'Garden set'),
  ({'b': '3', 'k': '1', 'h': '3', 's': '3'}, 'طقم القلب', 'Heart set'),
  ({'b': '4', 'k': '9', 'h': '4', 's': '6'}, 'طقم الشتاء', 'Winter set'),
];

/// Puts a piece on, and takes off what does not go with it. [open] says whether a piece is in the wardrobe yet.
void putOn(Outfit o, String id, {bool Function(String)? open}) {
  final k = id[0];
  void off(String ks) => ks.split('').forEach(o.remove);
  if (_full.contains(k)) {
    off('$_full${'bka'}');
    if ('pwy'.contains(k)) off('oftl');
    if (k == 'p' || k == 'w') off('hren');
    if (k == 'w') off('sgc');
  }
  if ('bk'.contains(k)) {
    off(_full);
    final n = int.parse(id.substring(1)) - 1, with0 = k == 'b' ? 'k${_skirtFor[n]}' : 'b${_topFor[n]}';
    if (k == 'b' || o['b'] == null) o[with0[0]] = open == null || open(with0) ? with0.substring(1) : '1';
  }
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
  final order = _tucked.contains(o['b']) && o['k'] != null ? ['b', 'k', ..._order.skip(2)] : _order;
  return [
    if (!boots) (shoes, false),
    ('girl', false),
    if (k0) ...one('k0'),
    if (r0) ('r0', false),
    for (final k in order) ...[if (o[k] != null) ...one('$k${o[k]}'), if (k == 'b' && b0) ('b0', false)],
  ];
}

/// What the boy wears, from back to front, as names of pictures 'r/bo-...'. The thobe has no trousers under it to be seen.
List<String> boyLayers(Outfit o, [String face = '']) {
  bool has(String k, String? n) => n != null && boyClothes[k]!.containsKey(int.parse(n));
  final t = o['t'] ?? '1';
  return [
    's${o['s'] ?? '1'}',
    if (t != '2')
      'b${has('b', o['b'])
          ? o['b']
          : has('b', t)
          ? t
          : '1'}',
    'h${has('h', o['h']) ? o['h'] : '1'}',
    't$t',
    if (const ['open', 'chew', 'teeth', 'sleep'].contains(face)) 'f-$face',
  ];
}

/// The steps of a boy's day, for each of its five times: key, picture (or a piece of clothing, which has no '/'), Arabic, English.
typedef DayStep = (String, String, String, String);
const boyDay = <List<DayStep>>[
  [
    ('bwake', 'r/rt-wake', 'أستيقظ', 'Wake up'),
    ('pray0', 'r/rt-pray', 'صلاة الفجر', 'Fajr'),
    ('bwash', 'r/br-tap', 'أغسل وجهي', 'Wash'),
    ('teeth0', 'r/hb-teeth', 'أسناني', 'Teeth'),
    ('bdress0', 'Bt3', 'ألبس', 'Get dressed'),
    ('meal0', 'r/hb-breakfast', 'الفطور', 'Breakfast'),
    ('bbag', 'r/hb-bag', 'حقيبتي', 'My bag'),
    ('bschool', 'r/rt-school', 'المدرسة', 'School'),
  ],
  [
    ('bdress1', 'Bt5', 'ملابس البيت', 'Home clothes'),
    ('pray1', 'r/rt-pray', 'صلاة الظهر', 'Dhuhr'),
    ('meal1', 'r/rt-lunch', 'الغداء', 'Lunch'),
    ('closet', 'r/hb-toys', 'أرتب غرفتي', 'Tidy up'),
  ],
  [
    ('pray2', 'r/rt-pray', 'صلاة العصر', 'Asr'),
    ('bdress2', 'Bt4', 'ملابس الرياضة', 'Sports clothes'),
    ('bball', 'r/hb-ball', 'كرة القدم', 'Football'),
    ('meal2', 'g/apple', 'وجبة خفيفة', 'Snack'),
    ('plant', 'r/rt-garden', 'الزراعة', 'Planting'),
    ('swim', 'r/rt-swim', 'السباحة', 'Swimming'),
    ('cook', 'r/rt-cook', 'الطبخ', 'Cooking'),
    ('rab', 'r/dy-rab', 'أرنبي', 'My rabbit'),
  ],
  [
    ('pray3', 'r/rt-pray', 'صلاة المغرب', 'Maghrib'),
    ('meal3', 'r/rt-dinner', 'العشاء', 'Dinner'),
    ('tea', 'r/dy-pot', 'شاي لجدتي', 'Tea for grandma'),
    ('gift', 'r/ui-gift', 'هدية لجدتي', 'A gift'),
  ],
  [
    ('pray4', 'r/rt-pray', 'صلاة العشاء', 'Isha'),
    ('bdress4', 'Bt1', 'البيجاما', 'Pyjamas'),
    ('teeth4', 'r/hb-teeth', 'أسناني', 'Teeth'),
    ('sleep', 'r/hb-sleep', 'أنام', 'Sleep'),
  ],
];

/// The steps of a girl's day, in the same order. Her clothes are the wardrobe itself, 'gwear' with the time.
/// [play] is the activity of the day, which has its place in the afternoon.
List<List<DayStep>> girlDay((String, String, String, String) play) {
  final [am, noon, asr, eve, night] = boyDay;
  DayStep wear(int time, String piece, String ar, String en) => ('gwear$time', piece, ar, en);
  return [
    [...am.take(4), wear(0, 'u1', 'ألبس', 'Get dressed'), ...am.skip(5)],
    [wear(1, 'b5', 'ملابس البيت', 'Home clothes'), ...noon.skip(1)],
    [
      asr[0],
      (play.$1, play.$4, 'نشاطي', 'My activity'),
      ...asr.sublist(3, 7),
      ('sew', 'r/rt-sew', 'الخياطة', 'Sewing'),
      ('read', 'r/hb-story', 'القراءة', 'Reading'),
    ],
    [eve[0], wear(3, 'd4', 'أجمل ثيابي', 'My best clothes'), ...eve.skip(1)],
    [night[0], wear(4, 'y1', 'البيجاما', 'Pyjamas'), ...night.skip(2)],
  ];
}

/// Whether what she wears suits the time of the day: school, home, a visit, the night. The afternoon asks for nothing.
bool suits(Outfit o, int time) {
  bool any(String ks) => ks.split('').any((k) => o[k] != null);
  final home = o['d'] != null || (o['b'] != null && o['k'] != null);
  return switch (time) {
    0 => dressed(o) && any('hr') && any('s') && any('g'),
    1 => home && !any('g'),
    3 => home && any('hr') && any('s') && any('nce'),
    4 => any('y'),
    _ => false,
  };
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

const roomPrayers = [
  ('صلاة الفجر', 'Fajr', 2),
  ('صلاة الظهر', 'Dhuhr', 4),
  ('صلاة العصر', 'Asr', 4),
  ('صلاة المغرب', 'Maghrib', 3),
  ('صلاة العشاء', 'Isha', 4),
];

/// Name, foods, drink, picture.
const roomMeals = [
  ('الفطور', 'Breakfast', ['r/dy-egg', 'r/dy-manousheh', 'r/dy-cheese', 'r/dy-yoghurt', 'g/banana'], 'r/dy-milk', 'r/hb-breakfast'),
  ('الغداء', 'Lunch', ['r/rt-lunch', 'r/dy-salad', 'r/dy-yoghurt', 'g/orange'], 'r/dy-water', 'r/rt-lunch'),
  ('وجبة خفيفة', 'Snack', ['g/apple', 'g/strawberry', 'r/dy-sandwich', 'g/grapes', 'r/dy-maamoul'], 'r/dy-juice', 'g/apple'),
  ('العشاء', 'Dinner', ['r/rt-dinner', 'r/dy-cheese', 'r/dy-dates', 'r/dy-sandwich'], 'r/dy-water', 'r/rt-dinner'),
];

/// The poses of the prayer (1 takbir, 2 standing, 3 bowing, 4 rising, 5 prostration, 6 sitting, 7 tashahhud, 8 salam):
/// what is said while moving from one to the next.
(String, String)? prayerWord(int from, int to) => to == 4
    ? ('سمع الله لمن حمده', 'Sami Allahu liman hamidah')
    : to == 3 || to == 5 || to == 6 || (to == 2 && (from == 5 || from == 7)) || (to == 7 && from == 5)
    ? ('الله أكبر', 'Allahu akbar')
    : null;

/// What a child's room remembers. Nothing is taken away for a day that was missed.
/// The boys' room is kept apart from the girls' (see [AppStore.roomData]).
class Room {
  Room(this._store);
  final AppStore _store;

  /// The time of the day that is open in the room, for the steps that ask what comes next.
  static int? now;
  bool get boy => !_store.girl;
  Json get _r => _store.roomData;

  Outfit get on => {for (final e in (_r['on'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'};
  set on(Outfit o) {
    _r['on'] = {...o};
    _store.saveRoom();
  }

  void wear(String id) {
    final o = on;
    boy ? o[id[1]] = id.substring(2) : putOn(o, id, open: open);
    on = o;
  }

  /// Touching a piece she wears takes it off.
  bool toggle(String id) {
    final o = on;
    final worn = o[id[0]] == id.substring(1);
    if (worn) {
      o.remove(id[0]);
      if (id[0] == 'k' && _tucked.contains(o['b'])) o.remove('b');
    } else {
      putOn(o, id, open: open);
    }
    on = o;
    return !worn;
  }

  /// Sets of which every piece is in the wardrobe.
  List<int> get sets => [
    for (final (i, x) in roomSets.indexed)
      if (x.$1.entries.every((e) => open('${e.key}${e.value}'))) i,
  ];
  bool wearsSet(int i) => roomSets[i].$1.entries.every((e) => on[e.key] == e.value);

  /// The set takes the place of all she wears but her necklace and bracelet; touched again, it comes off.
  bool toggleSet(int i) {
    final put = !wearsSet(i);
    on = {
      for (final e in on.entries)
        if ('nc'.contains(e.key)) e.key: e.value,
      if (put) ...roomSets[i].$1,
    };
    return put;
  }

  /// Pieces opened one a day before the gift became weekly, and the ones chosen since.
  int get opened => (_r['gf'] as int?) ?? 0;
  List<String> get _chosen => [for (final x in (_r['gx'] as List? ?? const [])) '$x'];
  bool open(String id) {
    final i = roomGifts.indexOf(id);
    return i < 0 || i < opened || _chosen.contains(id);
  }

  List<String> get closed => [
    for (final x in roomGifts)
      if (!open(x)) x,
  ];

  /// One gift a week, for girls. The week starts on Sunday.
  bool get giftDue => !boy && closed.isNotEmpty && (_r['gd'] == null || _week('${_r['gd']}') != _week(_store.today));
  static String _week(String day) {
    final d = DateTime.tryParse(day);
    return d == null ? day : AppStore.dayKey(DateTime(d.year, d.month, d.day - d.weekday % 7));
  }

  void takeGift(String id) {
    _r['gx'] = [..._chosen, id];
    _r['gd'] = _store.today;
    _store.saveRoom();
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

  /// The pieces of decoration in the room; [decorSetId] is the matched set whose colours they wear.
  /// Saved as in the web app, [[piece, x, y]]: the free places x and y are not used any more.
  List<String> get decor => [for (final d in (_r['dec'] as List? ?? const [])) '${(d as List)[0]}'];
  String? get decorSetId => _r['ds'] as String?;
  void decorate(List<String> pieces, String? set) {
    _r['dec'] = [
      for (final k in pieces.where(decorPieces.containsKey))
        () {
          final p = decorPlaces[decorPieces[k]!.$1]!, at = boy ? p.$2 : p.$1;
          return [k, at.$1, at.$2];
        }(),
    ];
    set == null ? _r.remove('ds') : _r['ds'] = set;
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

  /// The steps of the child's day, for each of its five times.
  List<List<DayStep>> get day => boy ? boyDay : girlDay(todayPlay);

  /// A new day begins in pyjamas; hers are the ones she chose last.
  void wakeUp() {
    final y = on['y'];
    on = boy ? {'t': '1', 'b': '1', 's': '1', 'h': '1'} : {'y': ?y};
  }

  /// The next step of the day at this time that is not done yet. After [key], the ones that follow it come first.
  DayStep? nextStep(int time, [String? key]) {
    final l = day[time], i = l.indexWhere((x) => x.$1 == key);
    for (final x in [...l.skip(i + 1), ...l]) {
      if (!did(x.$1)) return x;
    }
    return null;
  }
}
