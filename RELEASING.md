# Releasing open_video_flutter_sdk

Apps install the plugin as a Git dependency over public HTTPS. The release is an
immutable Git tag and a GitHub Release. `publish_to: none` keeps it off pub.dev.

## Cut a release

1. Confirm the exact Swift core tag is public and the matching
   `com.ezoic.openvideo:openvideo` version resolves on Maven Central. Keep the
   existing wrapper release on master until these dependencies are available.
2. Set the wrapper version in `pubspec.yaml`, `ios/open_video_flutter_sdk.podspec`,
   `CHANGELOG.md`, and the install tag in `README.md`. Bump the example app version.
   Update the Swift Package Manager pin and the Android dependency. For
   CocoaPods, replace `NativeCore/Sources` with the `Sources` tree from the same
   Swift tag and compare every file with the tag, including `PrivacyInfo.xcprivacy`.
   Flutter's CocoaPods build uses these sources and both privacy bundles. Its
   Swift Package Manager build uses the tagged Swift package and the wrapper privacy
   manifest.
3. Keep the example's Git ref and tracked lockfile on the existing release while
   preparing the candidate. Review the candidate, run checkout builds on Android and
   both iOS dependency routes, and verify playback before tagging. For the public
   release, review the exact source and full history before changing visibility.
4. Once CI passes on the reviewed candidate commit, create and push an annotated
   `vX.Y.Z` tag. The Release workflow checks the tag against `pubspec.yaml` and
   the podspec, analyzes and tests the plugin, then creates the GitHub Release.
   Tags with a prerelease suffix are marked prerelease.
5. In a follow-up commit, change the example ref to the published tag and run
   `flutter pub get` in `example/` to regenerate its lockfile. Check the lockfile
   resolves to the commit behind the public tag. Verify both example platforms from
   the release with empty Git credentials before delivering the install guide.
   Never move an existing release tag.

To rerun an existing tag, use Actions → Release → Run workflow → `tag`.

## Verify the example

Run these from the repository root of a disposable candidate test tree:

```sh
python3 .github/scripts/build_example.py checkout android
FLUTTER_SWIFT_PACKAGE_MANAGER=true python3 .github/scripts/build_example.py checkout ios
FLUTTER_SWIFT_PACKAGE_MANAGER=false python3 .github/scripts/build_example.py checkout ios
```

Use separate copies for the iOS routes, since Flutter updates the Xcode project
and generates different dependency files. If Flutter has a global Swift Package
Manager setting, set `flutter.config.enable-swift-package-manager` in the scratch
example's pubspec for the desired route so it takes precedence. Checkout mode
temporarily creates an example override to resolve the local plugin, checks the
resolved path, then removes the override and restores the original lockfile.
Android needs `ANDROID_HOME` and `ANDROID_SDK_ROOT`.

After the example pin matches the wrapper version, replace `checkout` with
`released` in the commands above. The script enforces the lockfile and checks the
resolved Git checkout. CI skips released builds and their uploads until the
example pin matches. The checkout builds still run.

The demo opens the host consent flow, then plays video `DdXGnZvrBZu` on
`hackasaur.us`. Choose **Playlist** or pass `--dart-define=PLAY=playlist` to play
`5tXyasXrAIp`. Look for `consent`, `configured hackasaur.us`, and
`content-started` in the app log.

- On an Android emulator, install `example/build/app/outputs/flutter-apk/app-debug.apk`
  with `adb install -r`, or run `flutter run -d <emulator-id>` from `example/`.
  For headless software rendering, pass `--no-enable-impeller`.
- On an iOS Simulator, install `example/build/ios/iphonesimulator/Runner.app` with
  `xcrun simctl install booted`, or run `flutter run -d <simulator-id>` from
  `example/`.
- For an Android phone, enable USB debugging and install the debug APK. For a
  physical iPhone, select the development signing team in
  `example/ios/Runner.xcworkspace` before running on the device.

The released example jobs upload `flutter-example-android-debug`,
`flutter-example-ios-simulator` (Swift Package Manager), and
`flutter-example-ios-simulator-cocoapods`. The iOS artifacts are unsigned
Simulator builds.
