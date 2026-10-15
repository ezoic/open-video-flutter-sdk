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
      ref: v0.1.1
```

iOS `Podfile`, inside `target 'Runner'`:

```ruby
pod 'OpenVideo', :git => 'git@github.com:ezoic/open-video-swift-sdk.git', :tag => 'v0.1.1'
```

Android `settings.gradle.kts` (Gradle builds the Kotlin core from the plain `0.1.1` tag):

```kotlin
sourceControl {
    gitRepository(uri("ssh://git@github.com/ezoic/open-video-kotlin-sdk.git")) {
        producesModule("com.ezoic.openvideo:openvideo")
    }
}
```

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

`example/` plays the `hackasaur.us` test video. Run with `flutter run`; add `--dart-define=PLAY=playlist` for the playlist.

## Run on a device

- Android: enable USB debugging, then in `example/` run `flutter build apk --debug` and `adb install -r build/app/outputs/flutter-apk/app-debug.apk` (or `adb install -r app-debug.apk` from the `flutter-example-android-debug` artifact of a passing CI run).
- iPhone: needs Ezoic Apple developer team signing for `com.ezoic.openVideoFlutterSdkExample`; pick the team in `example/ios/Runner.xcworkspace`, then `flutter run -d <device-id>`.

Details, Simulator/emulator steps and the release process: `RELEASING.md`.
