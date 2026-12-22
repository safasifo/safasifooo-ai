import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Opens the database on its own isolate so queries never block the UI.
QueryExecutor openConnection() => LazyDatabase(() async {
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  return NativeDatabase.createInBackground(
    File(p.join(dir.path, 'safasifooo.sqlite')),
    setup: (db) {
      db.execute('PRAGMA journal_mode = WAL');
      db.execute('PRAGMA synchronous = NORMAL');
    },
  );
});
