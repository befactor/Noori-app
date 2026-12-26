import 'dart:convert';

import 'package:flutter/services.dart';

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

/// All texts of the app, read once at start from assets/data/content.json.
class Content {
  Content._(this.dua, this.surahs, this.reciters, this.teacher, this.sara);
  final String dua;
  final List<Surah> surahs;
  final List<Reciter> reciters;

  /// Teacher lines inside teacher.mp3: text -> (from, to) in seconds.
  final Map<String, (double, double)> teacher;

  /// Teacher lines in single files: text -> number of the file in sara/.
  final Map<String, int> sara;

  static Future<Content> load(AssetBundle b) async => parse(await b.loadString('assets/data/content.json'));

  static Content parse(String source) {
    final j = jsonDecode(source) as Map<String, dynamic>;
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
    );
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
