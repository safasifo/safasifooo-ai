import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

/// One line of the append-only capture journal.
class JournalRecord {
  const JournalRecord(this.sequence, this.kind, this.data);
  final int sequence;
  final String kind;
  final Map<String, Object?> data;
}

class JournalReadResult {
  const JournalReadResult(this.records, this.validBytes, this.problems);
  final List<JournalRecord> records;

  /// Everything after this offset is a torn tail and is quarantined.
  final int validBytes;
  final List<String> problems;
}

/// Reads and writes `crc32hex<space>json\n` lines.
///
/// The Swift writer uses the same format (see JournalCodec.swift). A crash can
/// leave a partial last line; reading stops at the first damaged record so no
/// invented data enters the database.
class JournalCodec {
  static const schemaVersion = 1;

  static String encode(int seq, String kind, Map<String, Object?> data) {
    final body = jsonEncode({'v': schemaVersion, 'n': seq, 'k': kind, ...data});
    final crc = getCrc32(utf8.encode(body));
    return '${crc.toRadixString(16).padLeft(8, '0')} $body\n';
  }

  static JournalReadResult decode(Uint8List bytes) {
    final out = <JournalRecord>[];
    final problems = <String>[];
    var pos = 0, lastSeq = 0;
    while (pos < bytes.length) {
      final nl = bytes.indexOf(10, pos);
      if (nl < 0) {
        problems.add('torn tail of ${bytes.length - pos} bytes');
        break;
      }
      final line = Uint8List.sublistView(bytes, pos, nl);
      if (line.length < 10) {
        problems.add('short record at $pos');
        break;
      }
      final want = int.tryParse(
        ascii.decode(line.sublist(0, 8), allowInvalid: true),
        radix: 16,
      );
      final body = line.sublist(9);
      if (want == null || getCrc32(body) != want) {
        problems.add('checksum mismatch at $pos');
        break;
      }
      final Map<String, Object?> j;
      try {
        j = (jsonDecode(utf8.decode(body)) as Map).cast<String, Object?>();
      } on FormatException {
        problems.add('unreadable record at $pos');
        break;
      }
      final seq = j['n'] as int;
      if (j['v'] != schemaVersion) {
        problems.add('unsupported schema ${j['v']} at $pos');
        break;
      }
      // A repeated sequence is a retried write and is skipped.
      if (seq > lastSeq) {
        out.add(JournalRecord(seq, j['k'] as String, j));
        lastSeq = seq;
      }
      pos = nl + 1;
    }
    return JournalReadResult(out, pos, problems);
  }
}
