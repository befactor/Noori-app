import 'package:flutter/widgets.dart';

import 'content.dart';
import 'sound.dart';
import 'store.dart';
import 'teacher.dart';
import 'theme.dart';

/// Gives every screen the texts, the saved progress, the sounds and the teacher.
class App extends InheritedNotifier<AppStore> {
  App({super.key, required AppStore store, required this.content, required this.sound, required super.child})
    : teacher = Teacher(content, sound, store),
      super(notifier: store);
  final Content content;
  final Sound sound;
  final Teacher teacher;

  AppStore get store => notifier!;
  World get world => World.of(store.world);
  Reciter get reciter => content.reciters.firstWhere((r) => r.key == store.reciter, orElse: () => content.reciters.first);
  String t(String ar, String en) => store.t(ar, en);

  static App of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<App>()!;

  /// For callbacks: no rebuild is registered.
  static App read(BuildContext c) => c.getInheritedWidgetOfExactType<App>()!;

  @override
  bool updateShouldNotify(App oldWidget) => super.updateShouldNotify(oldWidget) || content != oldWidget.content;
}
