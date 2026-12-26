import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app.dart';
import 'core/content.dart';
import 'core/sound.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'screens/home.dart';
import 'screens/setup.dart';
import 'screens/start.dart';

class _Prefs implements Kv {
  _Prefs(this._p);
  final SharedPreferencesWithCache _p;
  @override
  String? read(String key) => _p.getString(key);
  @override
  Future<void> write(String key, String value) => _p.setString(key, value);
  @override
  Future<void> remove(String key) => _p.remove(key);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  final prefs = await SharedPreferencesWithCache.create(cacheOptions: const SharedPreferencesWithCacheOptions());
  final content = await Content.load(rootBundle);
  runApp(RabeeApp(store: AppStore(_Prefs(prefs)), content: content, sound: DeviceSound()));
}

class RabeeApp extends StatelessWidget {
  const RabeeApp({super.key, required this.store, required this.content, required this.sound, this.home});
  final AppStore store;
  final Content content;
  final Sound sound;

  /// A single screen, for tests.
  final Widget? home;

  @override
  Widget build(BuildContext context) => App(
    store: store,
    content: content,
    sound: sound,
    child: Builder(
      builder: (context) {
        final app = App.of(context);
        return MaterialApp(
          title: 'ربيع',
          debugShowCheckedModeBanner: false,
          locale: Locale(app.store.lang),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(
            fontFamily: body,
            colorScheme: ColorScheme.fromSeed(seedColor: app.world.pri, primary: app.world.pri),
            scaffoldBackgroundColor: app.world.bg2,
          ),
          home: home ?? const Gate(),
        );
      },
    ),
  );
}

/// Opening dua, then the first set-up if it is missing, then home.
class Gate extends StatefulWidget {
  const Gate({super.key});
  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  late bool _dua = App.read(context).store.duaDue;
  bool _setup = false;

  @override
  Widget build(BuildContext context) {
    final s = App.of(context).store;
    if (_dua) {
      return StartScreen(
        onDone: () {
          s.duaHeard();
          setState(() => _dua = false);
        },
      );
    }
    if (_setup || s.name.isEmpty || s.pin == null) {
      _setup = true;
      return SetupScreen(key: ValueKey(s.currentId), onDone: () => setState(() => _setup = false));
    }
    return HomeScreen(key: ValueKey(s.currentId), onNewChild: () => setState(() => _setup = true));
  }
}
