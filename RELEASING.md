# Releasing open_video_flutter_sdk

Private repo, never published to pub.dev (`publish_to: none`). Apps install the
plugin as a pub git dependency on a release tag, so a release is the tag plus a
GitHub Release with no files attached. Installs need a GitHub account that can
read this repo and the two native cores, `ezoic/open-video-swift-sdk` and
`ezoic/open-video-kotlin-sdk`.

## Cut a release

1. Release the native cores first if the plugin needs a new core version (see
   `RELEASING.md` in each core repo). The Kotlin core must have both tags
   `vX.Y.Z` and plain `X.Y.Z`: the Android build below looks up the plain one.
2. Set the same version `X.Y.Z` in:
   - `pubspec.yaml` (`version`)
   - `ios/open_video_flutter_sdk.podspec` (`s.version`)
   - `CHANGELOG.md` (new section)
   - `README.md` (`ref:` and `:tag =>` in §Install)

   When the plugin moves to a new core version, also update
   `ios/open_video_flutter_sdk.podspec` (`OpenVideo` dependency),
   `android/build.gradle.kts` (`com.ezoic.openvideo:openvideo:` dependency) and
   `example/ios/Podfile` (`OpenVideo` `:tag`). Bump `example/pubspec.yaml`
   `version` to `X.Y.Z+N`.
3. Push to `master`; wait for the `CI` workflow to pass (analyze, test, example
   Android debug APK, example iOS Simulator build).
4. `git tag -a vX.Y.Z -m "open_video_flutter_sdk X.Y.Z" && git push origin vX.Y.Z`.
5. The `Release` workflow checks the tag against `pubspec.yaml` and the podspec,
   runs `flutter analyze` and `flutter test`, and creates the GitHub Release. A tag
   that does not match fails before anything is created. Prerelease tags use a
   hyphen (`vX.Y.Z-rc.1`) and are marked prerelease.

Rerun an existing tag: Actions → Release → Run workflow → `tag`. If the release
already exists the rerun leaves it unchanged.

## Install in an app

See `README.md` §Install. The app's `pubspec.yaml` points at the tag:

```yaml
open_video_flutter_sdk:
  git:
    url: git@github.com:ezoic/open-video-flutter-sdk.git
    ref: vX.Y.Z
```

The machine running `flutter pub get`, `pod install` and the Android Gradle build
needs an SSH key that can read this repo and both cores.

## Run the example

The example in `example/` uses the plugin from this checkout (`path: ../`). It
configures `hackasaur.us` and plays video `DdXGnZvrBZu`; the **Playlist** button
(or `--dart-define=PLAY=playlist`) plays playlist `5tXyasXrAIp`. Logs to look for:
`configured hackasaur.us`, then `content-started`.

Local builds, run in `example/` with an SSH key that can read both cores (the
same commands CI runs):

```sh
flutter pub get
flutter build apk --debug                          # Android; needs ANDROID_HOME
flutter build ios --simulator --debug --no-codesign # iOS Simulator; Mac only
```

- Android emulator: boot an emulator, then
  `adb install -r build/app/outputs/flutter-apk/app-debug.apk`, or
  `flutter run -d <emulator-id>`. On a headless (software-rendered) emulator add
  `--no-enable-impeller` to `flutter run`, or the player never appears.
- iOS Simulator: boot a Simulator, then
  `xcrun simctl install booted build/ios/iphonesimulator/Runner.app`, or
  `flutter run -d <simulator-id>`.

## Install on a device

- Android phone: enable USB debugging, then either
  `adb install -r build/app/outputs/flutter-apk/app-debug.apk` from a local build, or
  download the `flutter-example-android-debug` artifact of a passing CI run
  (`gh run download <run-id> -n flutter-example-android-debug`) and
  `adb install -r app-debug.apk`. No store account needed.
- iPhone: needs a member of the Ezoic Apple developer team, the device registered
  on that team, and development signing for `com.ezoic.openVideoFlutterSdkExample`.
  Open `example/ios/Runner.xcworkspace` in Xcode, pick the team under Signing,
  then `flutter run -d <device-id>` from `example/`. The CI iOS artifact
  (`flutter-example-ios-simulator`) is an unsigned Simulator build and does not
  install on a phone.

## CI secrets

- `OV_KOTLIN_DEPLOY_KEY`: private half of a read-only deploy key on
  `ezoic/open-video-kotlin-sdk`; the Android job uses it to build the core from git.
- `OV_SWIFT_DEPLOY_KEY`: private half of a read-only deploy key on
  `ezoic/open-video-swift-sdk`; the iOS job uses it for `pod install`.

The `Release` workflow needs neither: it only checks versions, runs Dart analyze
and tests, and creates the release with the job's own token.
