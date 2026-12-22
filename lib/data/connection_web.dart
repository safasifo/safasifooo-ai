import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

/// Browser preview build only. The product targets iPhone.
QueryExecutor openConnection() => LazyDatabase(() async {
  final r = await WasmDatabase.open(
    databaseName: 'safasifooo',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  return r.resolvedExecutor;
});
