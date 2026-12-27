import 'dart:io';

import 'package:rabee/core/content.dart';
import 'package:rabee/core/store.dart';

String contentSource() => File('assets/data/content.json').readAsStringSync();
Content readContent() => Content.parse(contentSource());

final day1 = DateTime(2027, 1, 5, 10);

AppStore newStore({DateTime Function()? now, String name = 'سالم', bool girl = false, String lang = 'ar'}) {
  final s = AppStore(MemoryKv(), now: now ?? () => day1);
  s.lang = lang;
  s.pin = '1234';
  s.setChild(name: name, girl: girl);
  s.world = 'noor';
  s.duaHeard();
  return s;
}
