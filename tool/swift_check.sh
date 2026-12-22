#!/usr/bin/env bash
# Checks the native code on Linux, where Apple's frameworks do not exist.
#  1. parses every Swift file
#  2. type-checks them against small hand-written stand-ins (tool/swift)
#  3. runs the parts that need no Apple framework
#  4. writes a journal for the Dart import test
# This is NOT an iPhone build. Only Xcode can prove that the app compiles.
set -euo pipefail
cd "$(dirname "$0")/.."
SWIFT=${SWIFTC:-swiftc}
S=ios/Runner/Survey
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
"$SWIFT" -frontend -parse $S/*.swift ios/Runner/AppDelegate.swift
echo "parse: ok"
for f in $S/*.swift; do
  case $f in *SurveyApi.g.swift) continue;; esac
  { echo 'import Foundation'; grep -vE '^(@preconcurrency )?import ' "$f" |
    sed -E 's/ as CF(URL|Data|Dictionary)//; s/#available\(iOS [0-9.]+, \*\)/Bool.random()/'; } > "$T/$(basename "$f")"
done
"$SWIFT" -swift-version 5 -typecheck tool/swift/Stub.swift tool/swift/Api.swift "$T"/*.swift
echo "type-check against stand-ins: ok"
mkdir "$T/u"
"$SWIFT" -swift-version 5 -o "$T/u/run" $S/JournalCodec.swift $S/Letterbox.swift "$T/Crop.swift" tool/swift/main.swift
"$T/u/run" test/data/swift_journal.jsonl
