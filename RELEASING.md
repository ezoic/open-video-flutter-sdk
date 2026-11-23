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
3. Keep the example's SDK git `ref` on the existing release while preparing the
   new release. Push to `master` and wait for the `CI` workflow to pass on the
   exact commit you plan to tag. CI runs analysis, tests, and both example build
   modes on Android and iOS.
4. `git tag -a vX.Y.Z -m "open_video_flutter_sdk X.Y.Z" && git push origin vX.Y.Z`.
5. The `Release` workflow checks the tag against `pubspec.yaml` and the podspec,
   runs `flutter analyze` and `flutter test`, and creates the GitHub Release. A tag
   that does not match fails before anything is created. Prerelease tags use a
   hyphen (`vX.Y.Z-rc.1`) and are marked prerelease.
6. After the release exists, change `example/pubspec.yaml`'s git `ref` to the new
   tag, run `flutter pub get` to update `example/pubspec.lock`, and verify both
   native example builds. Review and push this follow-up commit; wait for CI.
   Never move an existing release tag.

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

The example in `example/` consumes the published plugin tag pinned in its
`pubspec.yaml` over HTTPS. CI verifies the Git checkout against the tag and
commit in the lockfile, then uploads the APK and Simulator app from that build.
Each platform job also builds the example against the SDK in the current
checkout after uploading the released build.

The example configures `hackasaur.us` and plays video `DdXGnZvrBZu`; the **Playlist** button
(or `--dart-define=PLAY=playlist`) plays playlist `5tXyasXrAIp`. Logs to look for:
`configured hackasaur.us`, then `content-started`.

Local builds need Git HTTPS credentials that can read this private wrapper repo
(for example, `gh auth setup-git` after `gh auth login`) and an SSH key that can
read both cores. Run the same checks and builds as CI from the repo root:

```sh
python3 .github/scripts/build_example.py released android # needs ANDROID_HOME
python3 .github/scripts/build_example.py released ios     # Mac only
```

Run the following emulator and Simulator commands from `example/`.

- Android emulator: boot an emulator, then
  `adb install -r build/app/outputs/flutter-apk/app-debug.apk`, or
  `flutter run -d <emulator-id>`. On a headless (software-rendered) emulator add
  `--no-enable-impeller` to `flutter run`, or the player never appears.
- iOS Simulator: boot a Simulator, then
  `xcrun simctl install booted build/ios/iphonesimulator/Runner.app`, or
  `flutter run -d <simulator-id>`.

## Test local plugin changes

From the repo root, run either checkout build to exercise unpublished SDK
changes:

```sh
python3 .github/scripts/build_example.py checkout android # needs ANDROID_HOME
python3 .github/scripts/build_example.py checkout ios     # Mac only
```

The script temporarily points the example at the current checkout and verifies
that Flutter resolved it there. It removes its own override and restores the
prior lockfile even if the build fails. If you already have an override, move
it aside before running either mode.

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

The released example's dependency resolution uses the CI job's token for HTTPS
access scoped to this wrapper repo. The `Release` workflow also uses scoped
access when its root `flutter pub get` resolves the example. It checks versions,
runs Dart analysis and tests, and creates the release with the job's own token.
