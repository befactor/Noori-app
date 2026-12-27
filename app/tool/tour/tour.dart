import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabee/core/content.dart';
import 'package:rabee/core/recite.dart';
import 'package:rabee/core/room.dart';
import 'package:rabee/core/sound.dart';
import 'package:rabee/core/store.dart';
import 'package:rabee/main.dart';
import 'package:rabee/screens/adhkar.dart';
import 'package:rabee/screens/after.dart';
import 'package:rabee/screens/certificate.dart';
import 'package:rabee/screens/day.dart';
import 'package:rabee/screens/draw.dart';
import 'package:rabee/screens/games.dart';
import 'package:rabee/screens/hadith.dart';
import 'package:rabee/screens/home.dart';
import 'package:rabee/screens/lesson.dart';
import 'package:rabee/screens/levels.dart';
import 'package:rabee/screens/map.dart';
import 'package:rabee/screens/meanings.dart';
import 'package:rabee/screens/own.dart';
import 'package:rabee/screens/parents.dart';
import 'package:rabee/screens/play.dart';
import 'package:rabee/screens/printables.dart';
import 'package:rabee/screens/ramadan.dart';
import 'package:rabee/screens/recite.dart';
import 'package:rabee/screens/room.dart';
import 'package:rabee/screens/room_boy.dart';
import 'package:rabee/screens/room_play.dart';
import 'package:rabee/screens/salah.dart';
import 'package:rabee/screens/stickers.dart';
import 'package:rabee/screens/stories.dart';
import 'package:rabee/screens/web_game.dart';

/// Not part of the app. Shows one screen after the other on a simulator, so that camera.py can take
/// pictures of the real thing, and plays each kind of recording once.
///   flutter build apk --release -t tool/tour/tour.dart      (or: flutter build ios --simulator -t ...)
const _camera = String.fromEnvironment('CAMERA', defaultValue: 'http://127.0.0.1:9009');

Future<void> _tell(String path) async {
  final c = HttpClient();
  try {
    final q = await c.getUrl(Uri.parse('$_camera/$path'));
    await (await q.close()).drain<void>();
  } catch (e) {
    debugPrint('camera: $e');
  } finally {
    c.close();
  }
}

Future<void> _say(String s) => _tell('say/${Uri.encodeComponent(s)}');

class _Mem implements Kv {
  final _m = <String, String>{};
  @override
  String? read(String key) => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
  @override
  Future<void> remove(String key) async => _m.remove(key);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) => unawaited(_say('ERROR ${d.exceptionAsString().split('\n').first}'));
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final content = await Content.load(rootBundle), sound = DeviceSound();
  await _say('started');

  AppStore store(String lang, bool girl) {
    final s = AppStore(_Mem())
      ..lang = lang
      ..pin = '1234'
      ..setChild(
        name: lang == 'ar'
            ? girl
                  ? 'مريم'
                  : 'سالم'
            : girl
            ? 'Mariam'
            : 'Salem',
        girl: girl,
      )
      ..world = 'noor'
      ..duaHeard();
    for (final id in [1, 114, 113]) {
      s.finishSurah(id);
      s.raceWon(id);
    }
    s.openToday(true);
    Room(s).on = {'d': '2', 'h': '4', 's': '2'};
    return s;
  }

  // every kind of recording, through the phone's own player
  Future<void> heard(String what, Future<Object> Function() f) async {
    final w = Stopwatch()..start();
    try {
      final r = await f().timeout(const Duration(seconds: 40));
      await _say('SOUND $what: $r after ${w.elapsedMilliseconds} ms');
    } catch (e) {
      await _say('SOUND $what: failed $e after ${w.elapsedMilliseconds} ms');
    }
  }

  // the phone's speech recognition: Android only with the permission given before, the simulator would stop at a question
  if (Platform.isIOS) {
    await _say('MIC alone: ${await const MethodChannel('rabee/speech').invokeMethod<bool>('local', 'ar-SA').onError((e, _) => null)}');
  } else {
    final r = Recital(content.surah(112).verses);
    r.addListener(() => unawaited(_say('MIC ${r.state.name}')));
    await r.start();
    await Future<void>.delayed(const Duration(seconds: 14));
    if (r.state == Hearing.listening) await r.stop();
    await Future<void>.delayed(const Duration(seconds: 3));
    await _say('MIC end: ${r.state.name}');
    r.dispose();
  }

  for (final lang in ['ar', 'en']) {
    final girl = store(lang, true), boy = store(lang, false)..addGoal(lang == 'ar' ? 'أصلي الفجر' : 'Pray Fajr', 'p:rt-pray', 7);
    final all = <(String, AppStore, Widget Function(), int)>[
      ('home', boy, () => HomeScreen(onNewChild: () {}), 4),
      ('map', boy, () => const MapScreen(), 4),
      ('lesson', boy, () => LessonScreen(surah: content.surahs.firstWhere((x) => x.id == 112)), 5),
      ('recite', girl, () => ReciteScreen(surah: content.surah(112)), 4),
      ('certificate', girl, () => CertificateScreen(surah: content.surah(114)), 5),
      ('colour', boy, () => const ColorScreen(page: 'cp-butterfly'), 4),
      ('hadith', girl, () => const HadithsScreen(), 4),
      ('adhkar', girl, () => const AdhkarScreen(), 4),
      ('stories', girl, () => const StoriesScreen(), 4),
      ('book', girl, () => const BookScreen.story(0), 5),
      ('companion', boy, () => const BookScreen.companion(1), 5),
      ('hadith-one', girl, () => const HadithScreen(index: 0), 5),
      ('meanings', boy, () => const MeaningsScreen(), 4),
      ('meaning', boy, () => MeaningScreen(surah: content.surah(112)), 4),
      ('day', boy, () => const DayScreen(), 4),
      ('goal', boy, () => const GoalsScreen(), 4),
      ('after', boy, () => const AfterScreen(), 5),
      ('friday', girl, () => const FridayScreen(), 4),
      ('name', girl, () => const NamesScreen(first: 0), 6),
      ('names', girl, () => const NamesScreen(all: true), 4),
      ('printables', boy, () => const PrintablesScreen(), 4),
      ('write', girl, () => PrintablesScreen(kind: lang == 'ar' ? 'ar' : 'en', page: 1), 4),
      ('games', girl, () => const GamesScreen(), 4),
      ('topic', boy, () => TopicScreen(next: () => const PairsScreen()), 4),
      ('levels', boy, () => LevelMap(id: 'pairs', title: ('الأزواج', 'Matching pairs'), game: () => const PairsScreen()), 4),
      ('room', girl, () => const RoomScreen(time: 0), 4),
      ('room-boy', boy, () => const BoyRoomScreen(time: 0), 4),
      ('meal', girl, () => const MealScreen(1), 4),
      ('drawings', boy, () => const DrawingsScreen(), 4),
      ('prayer', boy, () => const SalahScreen(), 4),
      ('ramadan', girl, () => const RamadanScreen(), 4),
      ('parents', boy, () => const ParentsScreen(), 4),
      for (final (i, g) in gameList.indexed)
        if (lang == 'ar' || i < 3) ('play-${g.$1}', boy, g.$5, 5),
      if (lang == 'ar') ('stickers', girl, () => const StickersScreen(), 4),
      if (lang == 'ar') ('swim', girl, () => const SwimScreen(), 6),
      if (lang == 'ar') ('funk', boy, () => const WebGameScreen.funk(), 40),
      if (lang == 'ar') ('river', boy, () => const WebGameScreen.river(), 40),
    ];
    for (final (name, s, screen, wait) in all) {
      runApp(
        KeyedSubtree(
          key: UniqueKey(),
          child: RabeeApp(store: s, content: content, sound: sound, home: screen()),
        ),
      );
      await Future<void>.delayed(Duration(seconds: wait));
      await _tell('shot/$lang-$name');
    }
    if (lang == 'ar') {
      runApp(const SizedBox());
      await sound.stop();
      await heard('dua', () => sound.voice('assets/web/dua.mp3'));
      await heard('Sara', () => sound.voice('assets/web/sara/1.mp3'));
      await heard('English story', () => sound.voice('assets/web/st/0e_g.mp3', from: 1, to: 3));
      await heard('part of a story', () => sound.voice('assets/web/st/11_g.mp3', from: 1, to: 3));
      for (final r in content.reciters) {
        await heard('${r.en}, 112:1', () => sound.reciteAyah(r, 112, 1));
      }
    }
  }

  // and once from the very start, like on a new phone
  runApp(RabeeApp(key: UniqueKey(), store: AppStore(_Mem()), content: content, sound: sound));
  await Future<void>.delayed(const Duration(seconds: 3));
  await _tell('shot/first-1');
  await _tell('done');
}
