import 'dart:math';

/// The rules of the simple games, without any drawing, so they can be tested.
/// Level 0 is up to five years, 1 up to seven, 2 above.
int levelOf(int age) => age <= 5
    ? 0
    : age <= 7
    ? 1
    : 2;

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
        for (final x in r.some(things, const [3, 4, 6][level])) ...[x, x],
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
  final n = const [4, 6, 9][level], two = r.some(things, 2), at = r.nextInt(n);
  return (items: [for (var i = 0; i < n; i++) i == at ? two[1] : two[0]], answer: at);
}

/// How many pictures there are, with three numbers to choose from.
Ask<int> howMany(int level, Random r, {int? not}) {
  int n;
  do {
    n = const [1, 2, 5][level] + r.nextInt(const [5, 7, 8][level]);
  } while (n == not);
  final o = {n};
  while (o.length < 3) {
    o.add(max(1, n + r.nextInt(5) - 2));
  }
  return Ask(o.toList()..sort(), n);
}

/// A row that repeats, and what comes after it.
Ask<String> whatNext(int level, Random r) {
  final u = level == 0 ? 2 : 2 + r.nextInt(2), all = r.some(things, u + 1), unit = all.take(u).toList();
  final len = u * 2 + (level == 0 ? 0 : r.nextInt(u));
  final answer = unit[len % u];
  return Ask(r.some([answer, ...r.some(all.where((x) => x != answer).toList(), 2)], 3), answer, shown: [for (var i = 0; i < len; i++) unit[i % u]]);
}

/// Colours that light up in an order, one more every time.
class OrderGame {
  OrderGame(int level, this._r) : goal = const [4, 6, 8][level] {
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

/// A letter to find among the balloons, never the same twice in a row.
Ask<int> letterAsk(int level, Random r, int count, {int? not}) {
  final pool = [
        for (var i = 0; i < min(count, const [8, 16, 99][level]); i++) i,
      ],
      answer = r.of(pool.where((i) => i != not).toList());
  return Ask(
    r.some([
      answer,
      ...r.some(pool.where((i) => i != answer).toList(), const [2, 2, 3][level]),
    ], 9),
    answer,
  );
}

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
  ], const [1, 2, 3][level]),
], 9);

const scoops = ['g/pink', 'g/green', 'g/yellow', 'g/cocoa'];
const fruits = ['g/strawberry', 'g/banana', 'g/apple', 'g/grapes', 'g/orange', 'g/kiwi'];

/// An order at the ice cream shop, from the cone up: scoops, sauce, sprinkles, cherry.
List<String> coneOrder(int level, Random r) => [
  'g/cone',
  ...r.some(scoops, level + 1),
  r.of(const ['g/syrup', 'g/berry']),
  if (level > 0) 'g/sprinkles',
  'g/cherry',
];

/// Fruits for a glass of juice: fruit -> how many.
Map<String, int> juiceOrder(int level, Random r) => {
  for (final f in r.some(fruits, const [2, 2, 3][level])) f: 1 + r.nextInt(const [2, 3, 4][level]),
};

/// What the ball games and the run ask about: a letter, a number, a colour or a shape.
enum Quiz { letter, number, color, shape }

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

/// A question with three choices, not the same as the one before.
class QuizAsk {
  QuizAsk(this.kind, this.ask);
  final Quiz kind;
  final Ask<int> ask;
  int get answer => ask.answer;
  List<int> get options => ask.options;

  static QuizAsk make(int level, Random r, int letters, {QuizAsk? not}) {
    while (true) {
      final kind = r.of(Quiz.values);
      final n = switch (kind) {
        Quiz.letter => min(letters, const [8, 16, 99][level]),
        Quiz.number => const [6, 10, 10][level],
        _ => 6,
      };
      final o = r.some([for (var i = 0; i < n; i++) i], 3), a = r.of(o);
      if (not == null || not.kind != kind || not.answer != a) return QuizAsk(kind, Ask(o, a));
    }
  }
}
