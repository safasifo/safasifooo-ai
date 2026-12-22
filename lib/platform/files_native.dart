import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

const bool hasFileSystem = true;

/// Private storage for recordings. Database rows hold only relative paths
/// because iOS may move the container between launches.
class FileStore {
  static Directory? _root;

  static Future<String> root() async {
    final r = _root ??= Directory(
      p.join((await getApplicationSupportDirectory()).path, 'Survey'),
    );
    await r.create(recursive: true);
    return r.path;
  }

  static String _abs(String rel) {
    final full = p.normalize(p.join(_root!.path, rel));
    if (!p.isWithin(_root!.path, full)) {
      throw ArgumentError.value(rel, 'rel', 'outside the survey folder');
    }
    return full;
  }

  static Future<List<String>> journals() async {
    final d = Directory(p.join(await root(), 'trips'));
    if (!await d.exists()) return [];
    final out = <String>[];
    await for (final e in d.list()) {
      if (e is! Directory) continue;
      final f = File(p.join(e.path, 'journal.jsonl'));
      if (await f.exists()) out.add(p.relative(f.path, from: _root!.path));
    }
    return out;
  }

  static Future<Uint8List> read(String rel) async {
    await root();
    return File(_abs(rel)).readAsBytes();
  }

  static Future<bool> exists(String rel) async {
    await root();
    return File(_abs(rel)).exists();
  }

  static Future<void> delete(String rel) async {
    await root();
    final f = File(_abs(rel));
    if (await f.exists()) await f.delete();
  }

  static Future<void> deleteTripFolder(String tripId) async {
    await root();
    final d = Directory(_abs(p.join('trips', tripId)));
    if (await d.exists()) await d.delete(recursive: true);
  }

  static Future<int> usedBytes() async {
    var n = 0;
    await for (final e in Directory(await root()).list(recursive: true)) {
      if (e is File) n += await e.length();
    }
    return n;
  }

  static ImageProvider? image(String? path) {
    if (path == null) return null;
    if (path.startsWith('assets/')) return AssetImage(path);
    return _root == null ? null : FileImage(File(_abs(path)));
  }

  static VideoPlayerController video(String path) => path.startsWith('assets/')
      ? VideoPlayerController.asset(path)
      : VideoPlayerController.file(File(_abs(path)));

  /// Writes to the temporary folder, opens the share sheet and cleans up.
  static Future<void> share(
    String name,
    Uint8List bytes, {
    String? mime,
    Rect? origin,
  }) async {
    final dir = await Directory(
      p.join((await getTemporaryDirectory()).path, 'exports'),
    ).create(recursive: true);
    final f = File(p.join(dir.path, name));
    await f.writeAsBytes(bytes, flush: true);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(f.path, mimeType: mime)],
          sharePositionOrigin: origin,
        ),
      );
    } finally {
      if (await f.exists()) await f.delete();
    }
  }
}
