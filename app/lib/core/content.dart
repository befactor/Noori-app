import 'dart:convert';

import 'package:flutter/services.dart';

import 'album.dart';

class Surah {
  Surah(this.id, this.ar, this.en, this.verses, this.sumAr, this.sumEn, this.words);
  final int id;
  final String ar, en;
  final List<String> verses;
  final String? sumAr, sumEn;

  /// Hard words: (ayah number, word, meaning).
  final List<(int, String, String)> words;
}

class Reciter {
  const Reciter(this.key, this.folder, this.ar, this.en);
  final String key, folder, ar, en;
}

class Hadith {
  const Hadith(this.i, this.title, this.text, this.meaning, {this.english});
  final int i;

  /// [text] is the hadith itself, always in Arabic, as it is recited; one is told by its meaning only, and of hadith 14 a child sees how it begins.
  final String title, text, meaning;

  /// The hadith in simple English words, when this is the English page.
  final String? english;

  /// Two hadiths have no recording of their text, only of their meaning.
  String? get voice => i == 7 || i == 13 ? null : 'assets/web/hs/${i + 1}.mp3';

  /// The meaning is recorded in Arabic only.
  String? get meaningVoice => english != null ? null : 'assets/web/nm/${i + 1}.mp3';
  String get picture => 'h$i';
}

class Dhikr {
  const Dhikr(this.id, this.text, this.times, this.audio);
  final String id, text;
  final int times;
  final String? audio;

  /// What a child is asked for: long counts are said once.
  int get need => times > 7 ? 1 : times;
  String? get voice => audio == null ? null : 'assets/web/af_$audio.mp3';
}

/// A story in pages. The child reads it as the hero, so texts and pictures have a boy's and a girl's version.
class Story {
  Story(this.i, this.title, this.value, this._pages, this._lesson, this.boy, this.forGirl, this._nar, {this.english = false});
  final bool english;
  final int i;
  final String title, value, _lesson, boy, forGirl;
  final List<String> _pages;
  final Json _nar;

  int get length => _pages.length;
  String _fill(String x, bool girl) => x
      .replaceAllMapped(RegExp(r'\[([^|\]]*)\|([^\]]*)\]'), (m) => girl ? m[2]! : m[1]!)
      .replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => m[1] == 'N' ? (girl ? forGirl : boy) : _words[m[1]]![girl ? 1 : 0]);
  static const _words = {
    'he': ['he', 'she'],
    'He': ['He', 'She'],
    'his': ['his', 'her'],
    'him': ['him', 'her'],
    'himself': ['himself', 'herself'],
  };
  String page(int p, bool girl) => _fill(_pages[p], girl);
  String lesson(bool girl) => _fill(_lesson, girl);

  /// Pages that were drawn with the child as the hero.
  static final _own = '0_0 1_1 2_1 3_0 3_2 4_1 5_2 5_4 6_1 6_2 6_4 7_2 7_6 8_2 8_4 9_3 9_4 10_0 10_2 10_3 11_1 11_2 11_3 12_2 12_3 13_0 13_3 14_0 14_1 14_2 15_1 16_2 16_3 17_1 17_2 18_0 18_2 19_0 19_2 19_3'
      .split(' ')
      .toSet();
  String picture(int p, bool girl) => _own.contains('${i}_$p') ? 'r/sh-${i}_$p-${girl ? 'g' : 'b'}' : 's${i}_$p';

  /// The recording of a page: (file, from, to). An English page that has none stays silent.
  (String, double, double)? voice(int p, bool girl) {
    if (english) return _part(girl ? 'g' : 'b', p);
    if (girl) {
      final at = (_nar['gi'] as List?)?.indexOf(p) ?? -1;
      if (at >= 0) return _part('g', at);
    }
    return _part('b', p);
  }

  (String, double, double)? _part(String who, int k) {
    final l = _nar[who] as List?;
    if (l == null || k >= l.length) return null;
    return ('assets/web/st/$i${english ? 'e' : ''}_$who.mp3', (l[k][0] as num).toDouble(), (l[k][1] as num).toDouble());
  }
}

/// A true story of a Companion, with its source. Its pictures show places and things only.
class Companion {
  Companion(this.i, this.title, this.en, this.value, this.pages, this.lesson, this.source, this._nar, {this.english = false});
  final bool english;
  final int i;
  final String title, en, value, lesson, source;
  final List<String> pages;
  final List<dynamic> _nar;
  String picture(int p) => 'r/cs-${i}_${p > 1 ? 1 : 0}';

  /// The recording of a page: (file, from, to).
  (String, double, double)? voice(int p) =>
      p < _nar.length ? ('assets/web/st/c${english ? 'e' : ''}$i.mp3', (_nar[p][0] as num).toDouble(), (_nar[p][1] as num).toDouble()) : null;
}

/// What is said after the prayer. [quran] is an id of the morning adhkar, for the parts from the Quran.
class AfterDhikr {
  const AfterDhikr(this.id, this.text, this.en, this.times, this.why, this.whyEn, this.source, this.sourceEn, {this.audio});
  final String id, text, en, why, whyEn, source, sourceEn;
  final int times;

  /// The recitation, for Ayat al-Kursi and the three surahs.
  final String? audio;
  bool get verse => audio != null;
  String? get voice => audio == null ? null : 'assets/web/af_$audio.mp3';
}

/// One of the names of Allah: its meaning and what a child does with it.
class DivineName {
  const DivineName(this.ar, this.en, this.mean, this.meanEn, this.act, this.actEn, this.source, this.sourceEn);
  final String ar, en, mean, meanEn, act, actEn, source, sourceEn;
}

/// Something good to know or to do in Ramadan or at Eid, with its source.
class Good {
  const Good(this.key, this.ar, this.en, {this.picture = '', this.source = '', this.sourceEn, this.more, this.moreEn});
  final String key, ar, en, picture, source;
  final String? sourceEn, more, moreEn;
}

/// One step of the prayer. [pose] is the number of its picture.
class PrayStep {
  const PrayStep(this.pose, this.ar, this.en, this.say, this.times, [this.rakah = 0]);
  final int pose, times, rakah;
  final String ar, en, say;
  String picture(bool girl) => 'r/ps-$pose-${girl ? 'g' : 'b'}';
}

typedef Json = Map<String, dynamic>;

/// All texts of the app, read once at start from assets/data/content.json.
class Content {
  Content._(
    this.dua,
    this.surahs,
    this.reciters,
    this.teacher,
    this.sara, {
    required this.hadiths,
    required this.morning,
    required this.evening,
    required this.tasbih,
    required this.stories,
    required this.companions,
    required this.hadithsEn,
    required this.storiesEn,
    required this.companionsEn,
    required this.ramadanDays,
    required this.ramadanRoutine,
    required this.eid,
    required this.prayer,
    required this.prayers,
    required this.after,
    required this.friday,
    required this.fridayHers,
    required this.names,
    required this.letters,
    required this.album,
  });
  final String dua;
  final List<Surah> surahs;
  final List<Reciter> reciters;

  /// Teacher lines inside teacher.mp3: text -> (from, to) in seconds.
  final Map<String, (double, double)> teacher;

  /// Teacher lines in single files: text -> number of the file in sara/.
  final Map<String, int> sara;
  final List<Hadith> hadiths;
  final List<Dhikr> morning, evening, tasbih;
  final List<Story> stories;
  final List<Companion> companions;

  /// The same texts for a child who uses the app in English, in the same order.
  final List<Hadith> hadithsEn;
  final List<Story> storiesEn;
  final List<Companion> companionsEn;
  List<Hadith> hadithsIn(bool ar) => ar ? hadiths : hadithsEn;
  List<Story> storiesIn(bool ar) => ar ? stories : storiesEn;
  List<Companion> companionsIn(bool ar) => ar ? companions : companionsEn;
  final List<Good> ramadanDays, ramadanRoutine, eid;

  /// The nine steps to learn, and the whole prayer for two, three and four rak'ahs.
  final List<PrayStep> prayer;
  final Map<int, List<PrayStep>> prayers;

  /// Adhkar after the prayer, the sunnahs of Friday (for a boy, for a girl), and the names of Allah.
  final List<AfterDhikr> after;
  final List<Good> friday, fridayHers;
  final List<DivineName> names;

  /// A picture and a word that begins with each letter ('ar', 'en'); the picture is empty where there is none yet.
  final Map<String, List<(String, String)>> letters;

  /// The sticker album and the scenes.
  final AlbumContent album;

  static Future<Content> load(AssetBundle b) async => parse(await b.loadString('assets/data/content.json'));

  static Content parse(String source) {
    final j = jsonDecode(source) as Json;
    List<T> list<T>(String k, T Function(int, Json) f) => [for (final (i, x) in (j[k] as List).indexed) f(i, x as Json)];
    final rm = j['ramadan'] as Json;
    List<T> rows<T>(List from, T Function(int, List) f) => [for (final (i, x) in from.indexed) f(i, x as List)];
    Good friday(Json x, bool her) => Good(
      x['k'] as String,
      x['ar'] as String,
      x['en'] as String,
      more: (her ? x['txtG'] : null) as String? ?? x['txt'] as String,
      moreEn: (her ? x['txtGEn'] : null) as String? ?? x['txtEn'] as String,
      picture: 'r/${x['p']}',
      source: x['src'] as String,
      sourceEn: x['srcEn'] as String,
    );
    PrayStep step(int i, List x) => PrayStep(x[0] as int, x[1] as String, x[2] as String, x[3] as String, x[4] as int, x.length > 5 ? x[5] as int : 0);
    Dhikr dhikr(int i, Json x) => Dhikr(x['id'] as String, x['text'] as String, x['n'] as int, x['audio'] as String?);
    Story story(int i, Json x, bool english) => Story(
      i,
      x['title'] as String,
      x['value'] as String,
      (x['text'] as String).split('\n'),
      x['lesson'] as String,
      x['hero'][0] as String,
      x['hero'][1] as String,
      x['nar'] as Json,
      english: english,
    );
    Companion companion(int i, Json x, bool english) => Companion(
      i,
      x['title'] as String,
      x['en'] as String,
      x['value'] as String,
      (x['pages'] as List).cast<String>(),
      x['lesson'] as String,
      x['source'] as String,
      x['nar'] as List? ?? const [],
      english: english,
    );
    return Content._(
      j['dua'] as String,
      [
        for (final s in j['surahs'] as List)
          Surah(s['id'] as int, s['ar'] as String, s['en'] as String, (s['v'] as List).cast<String>(), s['sum']?[0] as String?, s['sum']?[1] as String?, [
            for (final w in s['words'] as List) (w[0] as int, w[1] as String, w[2] as String),
          ]),
      ],
      [for (final r in j['reciters'] as List) Reciter(r['key'] as String, r['folder'] as String, r['ar'] as String, r['en'] as String)],
      {for (final k in j['teacher'] as List) k[0] as String: ((k[1] as num).toDouble(), (k[2] as num).toDouble())},
      {for (final (i, l) in (j['sara'] as List).indexed) l as String: i},
      hadiths: list('hadiths', (i, x) => Hadith(i, x['title'] as String, x['text'] as String, x['meaning'] as String)),
      morning: _ordered(list('morning', dhikr)),
      evening: _ordered(list('evening', dhikr)),
      tasbih: list('tasbih', dhikr),
      hadithsEn: list(
        'hadithsEn',
        (i, x) => Hadith(i, x['title'] as String, j['hadiths'][i]['text'] as String, x['meaning'] as String, english: x['text'] as String),
      ),
      stories: list('stories', (i, x) => story(i, x, false)),
      storiesEn: list('storiesEn', (i, x) => story(i, x, true)),
      companions: list('companions', (i, x) => companion(i, x, false)),
      companionsEn: list('companionsEn', (i, x) => companion(i, x, true)),
      ramadanDays: rows(rm['days'] as List, (i, x) => Good('$i', x[0] as String, x[1] as String, source: x[2] as String)),
      ramadanRoutine: rows(rm['routine'] as List, (i, x) => Good(x[0] as String, x[1] as String, x[2] as String, picture: 'r/${x[3]}', source: x[4] as String)),
      eid: rows(
        rm['eid'] as List,
        (i, x) => Good('e$i', x[0] as String, x[1] as String, more: x[2] as String, moreEn: x[3] as String, picture: 'r/${x[4]}', source: x[5] as String),
      ),
      prayer: rows(j['salah'] as List, step),
      prayers: {for (final e in (j['salahFull'] as Json).entries) int.parse(e.key): rows(e.value as List, step)},
      after: list('after', (i, x) {
        final k = x['k'] as String, m = (j['morning'] as List).cast<Json>().where((d) => d['id'] == k).firstOrNull;
        return AfterDhikr(
          k,
          m?['text'] as String? ?? x['ar'] as String,
          x['en'] as String,
          x['n'] as int,
          x['why'] as String,
          x['whyEn'] as String,
          x['src'] as String,
          x['srcEn'] as String,
          audio: m?['audio'] as String?,
        );
      }),
      friday: list('friday', (i, x) => friday(x, false)),
      fridayHers: list('friday', (i, x) => friday(x, true)),
      album: AlbumContent.parse(j['stickers'] as Json),
      letters: {
        for (final e in (j['letters'] as Json).entries)
          e.key: [
            // a name without a folder is one of img/r
            for (final x in e.value as List) (x[0] == '' || (x[0] as String).contains('/') ? x[0] as String : 'r/${x[0]}', x[1] as String),
          ],
      },
      names: list(
        'names',
        (i, x) => DivineName(
          x['ar'] as String,
          x['en'] as String,
          x['mean'] as String,
          x['meanEn'] as String,
          x['act'] as String,
          x['actEn'] as String,
          x['src'] as String,
          x['srcEn'] as String,
        ),
      ),
    );
  }

  /// The order of the morning, and of the evening with its own words, by how each one starts:
  /// Ayat al-Kursi, the three surahs, then the four that follow; all others come after them as they were.
  static final _order = [
    for (final x in const [
      'الله لا إله إلا هو',
      'قل هو الله أحد',
      'قل أعوذ برب الفلق',
      'قل أعوذ برب الناس',
      'رضيت بالله ربا',
      'اللهم إني أ[صم][بس][حي]ت أشهدك',
      'اللهم ما أ[صم][بس][حي]',
      'حسبي الله',
      'بسم الله الذي لا يضر',
    ])
      RegExp('^${x.replaceAll(RegExp('[أإآ]'), 'ا').replaceAll('ى', 'ي')}'),
  ];
  static List<Dhikr> _ordered(List<Dhikr> l) {
    int at(Dhikr d) {
      final x = bare(d.text), i = _order.indexWhere(x.startsWith);
      return i < 0 ? _order.length : i;
    }

    return [
      for (var k = 0; k <= _order.length; k++)
        for (final d in l)
          if (at(d) == k) d,
    ];
  }

  Surah surah(int id) => surahs.firstWhere((s) => s.id == id);
}

final _marks = RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');

/// Letters only, for comparing words (same rules as the web app).
String bare(String s) => s
    .replaceAll(_marks, '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll(RegExp(r'[^\u0621-\u064A\s]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Words of an ayah. Lone pause signs stay with the word before them.
List<String> wordsOf(String verse) {
  final out = <String>[];
  for (final w in verse.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
    if (bare(w).isEmpty && out.isNotEmpty) {
      out.last = '${out.last} $w';
    } else {
      out.add(w);
    }
  }
  return out;
}
