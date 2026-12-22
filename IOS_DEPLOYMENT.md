# Put the app on an iPhone

None of these steps has been run yet. They need a Mac with a current Xcode, or a hosted macOS runner for step 1.

## 1. Check that it compiles

On a Mac:

```
flutter pub get
flutter build ios --release --no-codesign
```

Without a Mac: push the repository to GitHub, open **Actions → iPhone build → Run workflow**. It never starts by itself. macOS minutes can cost more than Linux ones in a private repository, so check the current GitHub Actions billing page and keep the spending limit at zero.

## 2. Install on your own iPhone, free

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Select **Runner → Signing & Capabilities**, tick automatic signing and choose your Apple ID team.
3. If the bundle ID `com.safafrhna.safasifoooAi` is taken, change it there.
4. Connect the iPhone, turn on **Settings → Privacy & Security → Developer Mode**, and run `flutter run --release`.

With a free Apple ID the app stops opening after 7 days and must be installed again.

## 3. TestFlight, only when you decide to

TestFlight needs the paid Apple Developer Program, so nothing here has been activated. **Settle the YOLO11n licence first:** giving the app to testers is distribution. See [LICENSES.md](LICENSES.md).

1. Create the app in App Store Connect with the same bundle ID.
2. Put your team ID in `ios/ExportOptions.plist`.
3. Raise the build number in `pubspec.yaml` for each upload.
4. `flutter build ipa --release --export-options-plist=ios/ExportOptions.plist`
5. Upload the file from `build/ios/ipa` with Apple's Transporter app.

Already set: iOS 16 minimum, iPhone only, camera, location and photo texts, privacy manifest without data collection, and the export compliance flag. Never commit certificates, profiles or keys.

## 4. First field test

| Check | Expected |
|---|---|
| First start | Camera and location are asked for only when needed |
| Record 3 minutes, then stop | Three clips, analysis runs, replay opens |
| Replay | Boxes sit on the objects, and the marker follows the video |
| Pause and resume | A break in the route, no jump in the video |
| Close the app during recording | The trip is recovered on the next start |
| Phone call during recording | Recording stops or pauses safely and says why |
| Airplane mode | Everything still works |
| 30 minutes in a warm car | Detection slows before recording is affected |
| Landscape, both ways | Picture and boxes are upright |
| Export the package | GeoJSON opens in QGIS or ArcGIS Pro in the right place |

Have a passenger hold the phone or use a fixed mount.
