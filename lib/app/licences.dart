import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the non-Dart components to the licence page. Package licences are
/// collected by Flutter itself.
void registerBundledLicences() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Figtree font',
    ], await rootBundle.loadString('assets/fonts/Figtree-OFL.txt'));
    yield LicenseEntryWithLineBreaks([
      'Whisper font',
    ], await rootBundle.loadString('assets/fonts/Whisper-OFL.txt'));
    yield const LicenseEntryWithLineBreaks(
      ['YOLO11n and YOLOv8s models (Ultralytics)'],
      'Copyright Ultralytics. Licensed under the GNU Affero General Public '
      'License, version 3.0 (AGPL-3.0).\n\n'
      'Full text: https://www.gnu.org/licenses/agpl-3.0.html\n'
      'Source: https://github.com/ultralytics/ultralytics\n\n'
      'Distributing an app that contains this model requires offering the '
      "app's complete source code under the same licence, unless an Ultralytics "
      'Enterprise licence is held.',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Map data'],
      '© OpenStreetMap contributors, available under the Open Database Licence '
      '(ODbL) 1.0. https://www.openstreetmap.org/copyright\n\n'
      'Prepared from the Overture Maps Foundation release 2026-12-16.0. '
      'https://docs.overturemaps.org/attribution/',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Boreas Autonomous Driving Dataset'],
      'Sample drive in Vaughan, Ontario. University of Toronto Autonomous '
      'Systems Laboratory. Creative Commons Attribution 4.0 International. '
      'https://creativecommons.org/licenses/by/4.0/\n\n'
      'Changes made: a short section was cropped to 16:9 and encoded as video, '
      'and GPS was reduced to one position a second.\n\n'
      'Boreas Autonomous Driving Dataset was accessed on 22 December 2026 from '
      'https://registry.opendata.aws/boreas.',
    );
  });
}
