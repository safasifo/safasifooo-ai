import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';
import 'package:web/web.dart' as web;

const bool hasFileSystem = false;

/// Browser preview: only bundled assets exist.
class FileStore {
  static Future<String> root() async => '';
  static Future<List<String>> journals() async => [];
  static Future<Uint8List> read(String rel) => throw UnsupportedError(rel);
  static Future<bool> exists(String rel) async => false;
  static Future<void> delete(String rel) async {}
  static Future<void> deleteTripFolder(String tripId) async {}
  static Future<int> usedBytes() async => 0;
  static ImageProvider? image(String? path) =>
      path == null || !path.startsWith('assets/') ? null : AssetImage(path);
  static VideoPlayerController video(String path) =>
      VideoPlayerController.asset(path);

  static Future<void> share(
    String name,
    Uint8List bytes, {
    String? mime,
    Rect? origin,
  }) async {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: mime ?? 'application/octet-stream'),
    );
    final url = web.URL.createObjectURL(blob);
    (web.document.createElement('a') as web.HTMLAnchorElement)
      ..href = url
      ..download = name
      ..click();
    web.URL.revokeObjectURL(url);
  }
}
