## 0.2.2

* Use Open Video 0.2.1 on iOS, which no longer skips to the next playlist video when an ad ends.

## 0.2.1

* Use Open Video 0.2.3 on Android, which reports ad progress and ad end to IMA so in-stream ads play and content resumes after them.

## 0.2.0

* Use Open Video 0.2.0 and Ezoic Ads 1.26.0 on iOS and Android.
* Support both Swift Package Manager and CocoaPods on iOS, and Maven Central on Android.
* Require Flutter 3.41 or later.

## 0.1.2

* Use native Open Video 0.1.2 on iOS and Android.

## 0.1.1

* Use native Open Video 0.1.1 on iOS and Android.
* Bundle the Flutter wrapper privacy manifest on iOS.
* Add CI builds, private GitHub releases, and installation instructions.

## 0.1.0

* First release. Hosts the native Open Video players (iOS `OpenVideo` 0.1.0, Android `com.ezoic.openvideo:openvideo` 0.1.0).
* `OpenVideo.configure(domain)` and `OpenVideoPlayer(videoId:)` / `OpenVideoPlayer(playlistId:)` with `onContentStarted`, `onFailed`, `onPreviewLimit`.
