import 'dart:typed_data';

import 'package:gal/gal.dart';

enum Saved { yes, refused, failed }

/// Puts a finished picture among the photos of the phone. It can only add: the app never sees the photos that are there.
class PhotoSaver {
  const PhotoSaver();

  /// The phone asks for permission the first time.
  Future<Saved> save(Uint8List png, String name) async {
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) return Saved.refused;
      await Gal.putImageBytes(png, name: name);
      return Saved.yes;
    } on GalException catch (e) {
      return e.type == GalExceptionType.permissionDenied ? Saved.refused : Saved.failed;
    } catch (_) {
      return Saved.failed;
    }
  }
}

/// Tests put their own here.
PhotoSaver photos = const PhotoSaver();
