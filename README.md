# open_video_flutter_sdk

Open Video player for Flutter apps. The plugin shows the native Open Video player on iOS and Android; playback, ads and view tracking stay in those native players.

## Requirements

- iOS 15+, Android minSdk 24.
- Read access to the private repos `ezoic/open-video-swift-sdk` and `ezoic/open-video-kotlin-sdk` over SSH (`git@github.com:...`). Without a GitHub SSH key that can read them, `pod install` and the Android Gradle build fail to fetch the native players.

## Install

`pubspec.yaml`:

```yaml
dependencies:
  open_video_flutter_sdk:
    git:
      url: git@github.com:ezoic/open-video-flutter-sdk.git
      ref: v0.1.2
```

iOS: use CocoaPods with `platform :ios, '15.0'` and set the Runner deployment
target to iOS 15 or later. Inside the existing `target 'Runner'` block, alongside
Flutter's pod installation:

```ruby
use_frameworks! :linkage => :static
pod 'OpenVideo', :git => 'git@github.com:ezoic/open-video-swift-sdk.git', :tag => 'v0.1.2'
```

In the existing `post_install` loop, keep Flutter's build settings and set each
pod target's deployment target to iOS 15.0, as in `example/ios/Podfile`:

```ruby
flutter_additional_ios_build_settings(target)
target.build_configurations.each do |config|
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
end
```

Android `settings.gradle.kts` (Gradle builds the Kotlin core from the plain `0.1.2` tag):

```kotlin
sourceControl {
    gitRepository(uri("ssh://git@github.com/ezoic/open-video-kotlin-sdk.git")) {
        producesModule("com.ezoic.openvideo:openvideo")
    }
}
```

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

```dart
await OpenVideo.configure('yourdomain.com'); // hostname only
OpenVideoPlayer(
  videoId: 'DdXGnZvrBZu', // or playlistId:
  onContentStarted: () {},
  onFailed: (error) {},
  onPreviewLimit: (watchUrl) {},
);
```

The player stays black until `configure` finishes.

## Example

`example/` consumes the published SDK over HTTPS and plays the `hackasaur.us`
test video. Configure Git HTTPS access to this private repo (for example,
`gh auth login` then `gh auth setup-git`), in addition to SSH access to the cores.
Run `flutter run` inside `example/`; add `--dart-define=PLAY=playlist` for the
playlist. See `RELEASING.md` for local plugin development.

## Run on a device

- Android: enable USB debugging, then in `example/` run `flutter build apk --debug` and `adb install -r build/app/outputs/flutter-apk/app-debug.apk` (or `adb install -r app-debug.apk` from the `flutter-example-android-debug` artifact of a passing CI run).
- iPhone: needs Ezoic Apple developer team signing for `com.ezoic.openVideoFlutterSdkExample`; pick the team in `example/ios/Runner.xcworkspace`, then `flutter run -d <device-id>`.

Details, Simulator/emulator steps and the release process: `RELEASING.md`.
