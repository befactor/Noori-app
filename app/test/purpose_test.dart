import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Apple refuses a build that touches something private without a sentence that says why (ITMS-90683), and it counts
/// what the packages could do too, not only what this app does with them.
void main() {
  test('iPhone: every private thing that the packages reach has its sentence', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync(), packages = File('pubspec.yaml').readAsStringSync();
    const needs = {
      'gal:': ['NSPhotoLibraryAddUsageDescription', 'NSPhotoLibraryUsageDescription'],
      'speech_to_text:': ['NSMicrophoneUsageDescription', 'NSSpeechRecognitionUsageDescription'],
    };
    for (final MapEntry(key: package, value: keys) in needs.entries) {
      if (!packages.contains(package)) continue;
      for (final k in keys) {
        final said = RegExp('<key>$k</key>\\s*<string>([^<]+)</string>').firstMatch(plist)?.group(1) ?? '';
        expect(said.length, greaterThan(40), reason: '$package needs $k');
      }
    }
  });
}
