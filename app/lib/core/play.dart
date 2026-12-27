import 'dart:math';

/// The rules of the simple games, without any drawing, so they can be tested.
/// Every game has ten levels, 0 to 9, on its map. What changes from level to level is in this table (GLT of the web app).
const levels = <String, List<num>>{
  'pairs': [3, 3, 4, 4, 5, 5, 5, 6, 6, 6], // pairs on the board
  'seq': [3, 4, 4, 5, 5, 6, 6, 7, 7, 8], // the longest order to remember
  'rounds': [5, 6, 6, 7, 7, 8, 8, 9, 9, 10], // questions in a game
  'run': [6.5, 6.2, 5.9, 5.6, 5.3, 5.0, 4.7, 4.4, 4.2, 4.0], // seconds from one question to the next in the run
  'iceS': [1, 1, 2, 2, 2, 3, 3, 3, 3, 3], // scoops in the order
  'iceO': [2, 3, 3, 3, 4, 4, 4, 4, 4, 4], // scoops on the counter
  'juiO': [3, 3, 4, 4, 4, 5, 5, 5, 6, 6], // fruits on the counter
  'juiK': [2, 2, 2, 3, 3, 3, 4, 4, 4, 5], // different fruits in the order
  'juiR': [1, 1, 1, 2, 2, 2, 2, 3, 3, 3], // how many of the first fruit
  'wudu': [1, 1, 1, 2, 2, 2, 3, 3, 3, 3], // wrong choices beside each step of wudu
  'bal': [4, 4, 5, 5, 6, 6, 7, 7, 8, 8], // balloons to pop
  'balN': [1, 1, 2, 2, 2, 2, 3, 3, 3, 3], // other balloons in the sky
  'pool': [6, 8, 10, 12, 16, 18, 22, 26, 30, 30], // letters that can appear
  'sky': [13, 12.5, 12, 11.5, 11, 10, 9.5, 9, 8.5, 8], // seconds for a balloon to rise
};
int rule(String name, int level) => levels[name]![level].toInt();

/// Three steps of difficulty for what is not in the table.
int tierOf(int level) => level < 3
    ? 0
    : level < 7
    ? 1
    : 2;

/// The level of a game that is opened without its map.
int levelOf(int age) => age <= 5
    ? 1
    : age <= 7
    ? 4
    : 8;

/// Where a game keeps its levels, under the names of the web app. Games that are not here have no levels.
const levelIds = {
  'balloons': 'balloons',
  'football': 'afoot',
  'basket': 'abask',
  'run': 'arun',
  'ice': 'ice',
  'juice': 'juice',
  'pairs': 'pairs',
  'count': 'count',
  'wudu': 'wudu',
  'odd': 'odd',
  'next': 'next',
  'seq': 'seq',
};

/// One to three stars for a finished level.
int starsFor(int mistakes) => mistakes == 0
    ? 3
    : mistakes <= 2
    ? 2
    : 1;

/// Clear, very different pictures for looking, counting and remembering.
const things = [
  'g/apple',
  'g/banana',
  'g/strawberry',
  'g/orange',
  'g/grapes',
  'g/kiwi',
  'g/cat',
  'g/panda',
  'r/sk-star',
  'r/sk-moon',
  'r/sk-heart',
  'r/sk-flower',
  'r/sk-butterfly',
  'r/sk-sun',
];

extension Pick on Random {
  T of<T>(List<T> l) => l[nextInt(l.length)];
  List<T> some<T>(List<T> l, int n) => ([...l]..shuffle(this)).take(n).toList();
}

/// Two of each picture, face down.
class PairsGame {
  PairsGame(int level, Random r)
    : cards = r.some([
        for (final x in r.some(things, rule('pairs', level))) ...[x, x],
      ], 99);
  final List<String> cards;
  final done = <int>{};
  final open = <int>[];

  bool get over => done.length == cards.length;

  /// Null while only one card is open, then whether the two are the same.
  bool? turn(int i) {
    if (open.length == 2 || done.contains(i) || open.contains(i)) return null;
    open.add(i);
    if (open.length < 2) return null;
    if (cards[open[0]] != cards[open[1]]) return false;
    done.addAll(open);
    open.clear();
    return true;
  }

  void hide() => open.clear();
}

/// One question with pictures or numbers to choose from.
class Ask<T> {
  Ask(this.options, this.answer, {this.shown = const []});
  final List<T> options, shown;
  final T answer;
}

/// Many alike and one that is not. The options are places, the answer is the place of the other one.
({List<String> items, int answer}) oddOne(int level, Random r) {
  final n = const [4, 6, 9][tierOf(level)], two = r.some(things, 2), at = r.nextInt(n);
  return (items: [for (var i = 0; i < n; i++) i == at ? two[1] : two[0]], answer: at);
}

/// How many pictures there are, with three numbers to choose from.
Ask<int> howMany(int level, Random r, {int? not}) {
  int n;
  do {
    n = const [1, 2, 5][tierOf(level)] + r.nextInt(const [5, 7, 8][tierOf(level)]);
  } while (n == not);
  final o = {n};
  while (o.length < 3) {
    o.add(max(1, n + r.nextInt(5) - 2));
  }
  return Ask(o.toList()..sort(), n);
}

/// A row that repeats, and what comes after it.
Ask<String> whatNext(int level, Random r) {
  final u = tierOf(level) == 0 ? 2 : 2 + r.nextInt(2), all = r.some(things, u + 1), unit = all.take(u).toList();
  final len = u * 2 + (tierOf(level) == 0 ? 0 : r.nextInt(u));
  final answer = unit[len % u];
  return Ask(r.some([answer, ...r.some(all.where((x) => x != answer).toList(), 2)], 3), answer, shown: [for (var i = 0; i < len; i++) unit[i % u]]);
}

/// Colours that light up in an order, one more every time.
class OrderGame {
  OrderGame(int level, this._r) : goal = rule('seq', level) {
    more();
  }
  final Random _r;
  final int goal;
  final order = <int>[];
  int at = 0;

  void more() {
    order.add(_r.nextInt(4));
    at = 0;
  }

  bool get over => order.length >= goal && at == order.length;

  /// Whether the touch was right. After a wrong one the child starts the same order again.
  bool touch(int i) {
    if (order[at] != i) {
      at = 0;
      return false;
    }
    at++;
    return true;
  }

  bool get finished => at == order.length;
}

const arabicLetters = 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي';

/// The steps of wudu in their order: picture, short name, the recorded line, English.
const wuduSteps = [
  ('g/hands', 'الكفان', 'أغسل كفي', 'I wash my hands'),
  ('g/mouth', 'الفم', 'أتمضمض بالماء', 'I rinse my mouth'),
  ('g/nose', 'الأنف', 'أستنشق الماء وأستنثر', 'I rinse my nose'),
  ('g/face', 'الوجه', 'أغسل وجهي', 'I wash my face'),
  ('g/arms', 'الذراعان', 'أغسل يدي إلى المرفقين اليمنى ثم اليسرى', 'I wash up to my elbows, right then left'),
  ('g/head', 'الرأس', 'أمسح رأسي', 'I wipe my head'),
  ('g/ears', 'الأذنان', 'أمسح أذني', 'I wipe my ears'),
  ('g/feet', 'القدمان', 'أغسل قدمي إلى الكعبين اليمنى ثم اليسرى', 'I wash my feet to the ankles, right then left'),
];

List<int> wuduChoices(int level, int step, Random r) => r.some([
  step,
  ...r.some([
    for (var i = 0; i < 8; i++)
      if (i != step) i,
  ], rule('wudu', level)),
], 9);

const scoops = ['g/pink', 'g/green', 'g/yellow', 'g/cocoa'];
const fruits = ['g/strawberry', 'g/banana', 'g/apple', 'g/grapes', 'g/orange', 'g/kiwi'];

/// An order at the ice cream shop, from the cone up: scoops, sauce, sprinkles, cherry.
List<String> coneOrder(int level, Random r) => [
  'g/cone',
  ...r.some(scoops, rule('iceS', level)),
  r.of(const ['g/syrup', 'g/berry']),
  if (tierOf(level) > 0) 'g/sprinkles',
  'g/cherry',
];

/// Fruits for a glass of juice: fruit -> how many.
Map<String, int> juiceOrder(int level, Random r) => {for (final (i, f) in r.some(fruits, rule('juiK', level)).indexed) f: i == 0 ? rule('juiR', level) : 1};

/// What the balloons, the ball games and the run ask about.
enum Quiz { letter, english, number, shape, color }

/// What the child chose to learn, under the names of the web app: key, Arabic, English.
const topics = [
  ('let', 'حروف عربية', 'Arabic letters'),
  ('en', 'حروف إنجليزية', 'English letters'),
  ('num', 'الأرقام', 'Numbers'),
  ('shp', 'الأشكال', 'Shapes'),
  ('col', 'الألوان', 'Colours'),
  ('mix', 'منوع', 'A mix'),
];
const quizColors = [
  (0xFFF0524F, 'الأحمر', 'red'),
  (0xFFFFC93C, 'الأصفر', 'yellow'),
  (0xFF2F8DEB, 'الأزرق', 'blue'),
  (0xFF38B764, 'الأخضر', 'green'),
  (0xFF8B5BD6, 'البنفسجي', 'purple'),
  (0xFFFF8A2B, 'البرتقالي', 'orange'),
];
const quizShapes = [('الدائرة', 'circle'), ('المربع', 'square'), ('المثلث', 'triangle'), ('النجمة', 'star'), ('القلب', 'heart'), ('الهلال', 'crescent')];
const digitNames = ['صفر', 'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة', 'ستة', 'سبعة', 'ثمانية', 'تسعة'];

/// A question with three choices or more, not the same as the one before.
class QuizAsk {
  QuizAsk(this.kind, this.ask);
  final Quiz kind;
  final Ask<int> ask;
  int get answer => ask.answer;
  List<int> get options => ask.options;

  static QuizAsk make(int level, Random r, {String topic = 'mix', int choices = 3, QuizAsk? not}) {
    final at = topics.indexWhere((x) => x.$1 == topic);
    while (true) {
      final kind = at < 0 || at == 5 ? r.of(Quiz.values) : Quiz.values[at];
      final n = switch (kind) {
        Quiz.letter => min(28, rule('pool', level)),
        Quiz.english => min(26, rule('pool', level)),
        Quiz.number => const [6, 10, 10][tierOf(level)],
        _ => 6,
      };
      final o = r.some([for (var i = 0; i < n; i++) i], choices), a = r.of(o);
      if (not == null || not.kind != kind || not.answer != a) return QuizAsk(kind, Ask(o, a));
    }
  }
}
