# open_video_flutter_sdk

Open Video player for Flutter apps. The plugin shows the native Open Video player on iOS and Android; playback, ads and view tracking stay in those native players.

## Requirements

- Flutter 3.41.0 or later with Dart 3.13.4 or later in the Dart 3 series. Flutter 3.47.5 ships Dart 3.13.4 and is the tested toolchain.
- iOS 15+ and Android minSdk 24.
- Use Xcode 26.6 or later for the iOS Swift Package Manager build.

## Install

Add the Git dependency to `pubspec.yaml`:

```yaml
dependencies:
  open_video_flutter_sdk:
    git:
      url: https://github.com/ezoic/open-video-flutter-sdk.git
      ref: v0.2.2
```

If your app uses the Ezoic Ads Flutter API directly, declare the same exact Git
dependency that Open Video uses:

```yaml
  ezoic_flutter_sdk:
    git:
      url: https://github.com/ezoic/flutter-sdk.git
      ref: v1.26.0
```

**iOS:** Set the Runner deployment target to iOS 15 or later. Flutter's Swift
Package Manager integration resolves the public Open Video package automatically.
For CocoaPods, set `platform :ios, '15.0'` in the Podfile and add
`use_frameworks! :linkage => :static` inside the existing `target 'Runner'`
block. Flutter installs the plugin and its Ads dependency. If needed, set the
pod targets' deployment target in `post_install` as in `example/ios/Podfile`.

**Android:** Include `google()` and `mavenCentral()` in your Gradle repositories.
Gradle resolves `com.ezoic.openvideo:openvideo:0.2.3` from Maven Central.

Use Android Gradle plugin 8.13.2 (matching the core) in `settings.gradle.kts`.
In the app's `build.gradle.kts`, set `minSdk = 24` or later and enable Java 17
and core library desugaring:

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
```

Set `NSUserTrackingUsageDescription` in the iOS app's `Info.plist` to explain
its ad-tracking permission request; use wording appropriate to your app.

Host apps also need their own Google Mobile Ads app ID (iOS `GADApplicationIdentifier`, Android `com.google.android.gms.ads.APPLICATION_ID`). The example uses Google's sample IDs.

## Use

When a screen is visible, initialize Ads and let the app show the consent dialog
before mounting the player. Use the publisher's hostname in both calls.

```dart
import 'package:ezoic_flutter_sdk/ezoic_flutter_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:open_video_flutter_sdk/open_video_flutter_sdk.dart';

try {
  await EzoicAds.initialize(
    const EzoicConfiguration(domain: 'yourdomain.com', autoPresentConsent: false),
  );
  final consent = await EzoicAds.presentConsentIfRequired();
  if (consent is Failed) {
    debugPrint('Consent failed (${consent.code}): ${consent.message}');
  }
} catch (error) {
  debugPrint('Ads setup failed: $error'); // the video can still play
}
await OpenVideo.configure('yourdomain.com');
```

`EzoicAds.initialize` throws if Ads cannot start, so catch it before calling `OpenVideo.configure`. A returned consent failure still allows video playback. Depending on the failure, Ads can stay gated or Google can treat the request as limited ads.

Then render the widget:

```dart
OpenVideoPlayer(
  videoId: 'DdXGnZvrBZu', // or playlistId:
  onContentStarted: () {},
  onFailed: (error) {},
  onPreviewLimit: (watchUrl) {},
);
```

## Example

The example uses `hackasaur.us` and supports both single-video and playlist
playback. Run `flutter run` inside `example/` after the example pin is updated to
the published tag. Add `--dart-define=PLAY=playlist` to start in playlist mode.
See `RELEASING.md` for candidate builds from a local checkout.

## Run on a device

- Android: enable USB debugging, then in `example/` run `flutter build apk --debug` and `adb install -r build/app/outputs/flutter-apk/app-debug.apk` (or `adb install -r app-debug.apk` from the `flutter-example-android-debug` artifact of a passing CI run).
- iPhone: needs Ezoic Apple developer team signing for `com.ezoic.openVideoFlutterSdkExample`; pick the team in `example/ios/Runner.xcworkspace`, then `flutter run -d <device-id>`.

Details, Simulator/emulator steps and the release process: `RELEASING.md`.
