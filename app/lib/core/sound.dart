import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'content.dart';

enum Fx { tap, pop, ok, no, clap, drop, knock, chirp, splash, water, brush, soap }

/// What the screens need from audio. There is no device speech in the app: only recordings.
abstract class Sound {
  /// Plays a recording from the app. Completes when it ends or is stopped; false when it was cut or failed.
  Future<bool> voice(String asset, {double? from, double? to});

  /// Plays one ayah of the reciter. Throws [AudioUnavailable] when it is not saved and there is no internet.
  Future<Duration> reciteAyah(Reciter r, int surah, int ayah);

  /// 0..1 through the ayah that is playing.
  ValueListenable<double> get progress;

  /// Saves the ayahs of a surah on the device, so the lesson works without internet later.
  Future<void> saveSurah(Reciter r, Surah s);

  void fx(Fx f);
  Future<void> stop();
  Future<void> pause();
  Future<void> resume();
}

class AudioUnavailable implements Exception {}

/// The reciter's recordings: downloaded once, then read from the device.
class ReciterFiles {
  ReciterFiles({http.Client? client, Future<Directory> Function()? folder})
    : _client = client ?? http.Client(),
      _folder = folder ?? getApplicationSupportDirectory;
  final http.Client _client;
  final Future<Directory> Function() _folder;
  static const _host = 'https://everyayah.com/data';
  final _busy = <String, Future<File>>{};

  static String address(Reciter r, int surah, int ayah) => '$_host/${r.folder}/${_three(surah)}${_three(ayah)}.mp3';

  static String _three(int n) => n.toString().padLeft(3, '0');

  /// Throws [AudioUnavailable] when the recording is not saved and can't be downloaded.
  Future<File> get(Reciter r, int surah, int ayah) {
    final name = '${_three(surah)}${_three(ayah)}.mp3', id = '${r.key}/$name';
    // the callback must not return the removed future: it would wait for itself
    return _busy[id] ??= _fetch(r, id, name).whenComplete(() {
      _busy.remove(id);
    });
  }

  Future<File> _fetch(Reciter r, String id, String name) async {
    try {
      final f = File('${(await _folder()).path}/recite/$id');
      if (await f.exists()) return f;
      final res = await _client.get(Uri.parse('$_host/${r.folder}/$name')).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200 || res.bodyBytes.length < 1000) throw AudioUnavailable();
      await f.parent.create(recursive: true);
      final part = File('${f.path}.part');
      await part.writeAsBytes(res.bodyBytes, flush: true);
      return await part.rename(f.path);
    } on AudioUnavailable {
      rethrow;
    } catch (_) {
      throw AudioUnavailable();
    }
  }
}

class DeviceSound implements Sound {
  final _voice = AudioPlayer();
  final _fx = {for (final f in Fx.values) f: AudioPlayer()};
  final _progress = ValueNotifier<double>(0);
  int _turn = 0;

  @override
  ValueListenable<double> get progress => _progress;

  DeviceSound() {
    for (final f in Fx.values) {
      unawaited(_fx[f]!.setAsset('assets/fx/${f.name}.wav').then<void>((_) {}, onError: (_) {}));
    }
    _voice.positionStream.listen((p) {
      final d = _voice.duration;
      if (d != null && d.inMilliseconds > 0) _progress.value = (p.inMilliseconds / d.inMilliseconds).clamp(0, 1);
    });
  }

  /// [length] is the length of a part of a longer recording: it also ends when that time is reached,
  /// because not every device reports the end of a part.
  Future<bool> _playToEnd(int my, [Duration? length]) async {
    // play() completes at the end, or when the player is paused; a pause must not count as the end.
    final failed = Completer<void>();
    unawaited(
      _voice.play().catchError((_) {
        if (!failed.isCompleted) failed.complete();
      }),
    );
    // a phone that refuses to start the sound must not leave the child waiting
    final watch = Timer(const Duration(seconds: 7), () {
      if (my == _turn && _voice.playing && _voice.position < const Duration(milliseconds: 50) && !failed.isCompleted) failed.complete();
    });
    await Future.any([
      failed.future,
      _voice.processingStateStream.firstWhere((s) => s == ProcessingState.completed || my != _turn),
      if (length != null) _voice.positionStream.firstWhere((p) => p >= length - const Duration(milliseconds: 30) || my != _turn, orElse: () => Duration.zero),
    ]);
    watch.cancel();
    if (my != _turn) return false;
    if (failed.isCompleted) {
      await _voice.pause();
      return false;
    }
    // the player must not start the next recording by itself while it is being prepared
    await _voice.pause();
    return my == _turn;
  }

  @override
  Future<bool> voice(String asset, {double? from, double? to}) async {
    final my = ++_turn;
    _progress.value = 0;
    try {
      Duration at(double s) => Duration(milliseconds: (s * 1000).round());
      final whole = AudioSource.asset(asset), part = from != null && to != null;
      if (_voice.playing) await _voice.pause();
      await _voice.setAudioSource(part ? ClippingAudioSource(child: whole, start: at(from), end: at(to)) : whole);
      if (my != _turn) return false;
      return await _playToEnd(my, part ? at(to - from) : null);
    } catch (_) {
      return false;
    }
  }

  final _files = ReciterFiles();

  @override
  Future<Duration> reciteAyah(Reciter r, int surah, int ayah) async {
    final my = ++_turn;
    _progress.value = 0;
    final f = kIsWeb ? null : await _files.get(r, surah, ayah);
    if (my != _turn) return Duration.zero;
    if (_voice.playing) await _voice.pause();
    final Duration d;
    try {
      // the browser copy, made only for trying the screens, has no files of its own
      d = await (f == null ? _voice.setUrl(ReciterFiles.address(r, surah, ayah)) : _voice.setFilePath(f.path)) ?? const Duration(seconds: 3);
    } catch (_) {
      if (my != _turn) return Duration.zero;
      throw AudioUnavailable();
    }
    if (my != _turn) return Duration.zero;
    if (!await _playToEnd(my) && my == _turn) throw AudioUnavailable();
    return d;
  }

  @override
  Future<void> saveSurah(Reciter r, Surah s) async {
    if (kIsWeb) return;
    for (var i = 1; i <= s.verses.length; i++) {
      try {
        await _files.get(r, s.id, i);
      } catch (_) {
        return;
      }
    }
  }

  @override
  void fx(Fx f) {
    final p = _fx[f]!;
    unawaited(p.seek(Duration.zero).then<void>((_) => p.play()).catchError((_) {}));
  }

  @override
  Future<void> stop() async {
    _turn++;
    await _voice.stop();
  }

  @override
  Future<void> pause() => _voice.pause();

  @override
  Future<void> resume() async => unawaited(_voice.play());
}

/// For tests and screenshots: nothing is heard, every recording "lasts" a fixed time.
class SilentSound implements Sound {
  SilentSound({this.length = const Duration(seconds: 2), this.offline = false});
  final Duration length;
  bool offline;
  final said = <String>[];
  final played = <Fx>[];
  final _progress = ValueNotifier<double>(0);
  int _turn = 0;
  Completer<void>? _paused;

  @override
  ValueNotifier<double> get progress => _progress;

  Future<bool> _run() async {
    final my = ++_turn;
    for (var i = 1; i <= 10; i++) {
      await Future<void>.delayed(length ~/ 10);
      if (_paused != null) await _paused!.future;
      if (my != _turn) return false;
      _progress.value = i / 10;
    }
    return true;
  }

  @override
  Future<bool> voice(String asset, {double? from, double? to}) {
    said.add(from == null ? asset : '$asset@$from');
    return _run();
  }

  @override
  Future<Duration> reciteAyah(Reciter r, int surah, int ayah) async {
    if (offline) throw AudioUnavailable();
    said.add('$surah:$ayah');
    await _run();
    return length;
  }

  @override
  Future<void> saveSurah(Reciter r, Surah s) async {}
  @override
  void fx(Fx f) => played.add(f);
  @override
  Future<void> stop() async {
    _turn++;
    _paused?.complete();
    _paused = null;
  }

  @override
  Future<void> pause() async => _paused ??= Completer<void>();
  @override
  Future<void> resume() async {
    _paused?.complete();
    _paused = null;
  }
}
