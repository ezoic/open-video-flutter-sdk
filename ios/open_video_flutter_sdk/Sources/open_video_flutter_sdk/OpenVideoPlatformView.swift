import Flutter
import UIKit
#if canImport(OpenVideo)
import OpenVideo
#endif

/// The event channel retains its handler strongly; registering the view itself would keep
/// the view (and its playing player) alive forever. This proxy holds the view weakly.
private final class WeakStreamHandler: NSObject, FlutterStreamHandler {
  weak var target: OpenVideoPlatformView?

  init(_ target: OpenVideoPlatformView) {
    self.target = target
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    target?.sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    target?.sink = nil
    return nil
  }
}

final class OpenVideoPlatformView: NSObject, FlutterPlatformView, OpenVideoPlayerDelegate {
  private let root: UIView
  private var player: OpenVideoPlayerView?
  private let channel: FlutterEventChannel
  fileprivate var sink: FlutterEventSink?

  init(frame: CGRect, viewId: Int64, args: [String: Any], messenger: FlutterBinaryMessenger) {
    let videoId = args["videoId"] as? String
    let playlistId = args["playlistId"] as? String
    let created: OpenVideoPlayerView?
    if let videoId, !videoId.isEmpty {
      created = OpenVideoPlayerView(videoId: videoId)
    } else if let playlistId, !playlistId.isEmpty {
      created = OpenVideoPlayerView(playlistId: playlistId)
    } else {
      created = nil
    }
    if let created {
      created.frame = frame
      root = created
      player = created
    } else {
      let box = UIView(frame: frame)
      box.backgroundColor = .black
      root = box
      player = nil
    }
    channel = FlutterEventChannel(
      name: "com.ezoic/open_video_flutter_sdk/events/\(viewId)",
      binaryMessenger: messenger
    )
    super.init()
    player?.delegate = self
    channel.setStreamHandler(WeakStreamHandler(self))
  }

  func view() -> UIView { root }

  deinit {
    player?.delegate = nil
    player?.removeFromSuperview()
    sink = nil
    // The proxy's weak target is already nil here, so no callback reaches this object.
    channel.setStreamHandler(nil)
  }

  func openVideoPlayerDidStartContent(_ player: OpenVideoPlayerView) {
    sink?(["event": "contentStarted"])
  }

  func openVideoPlayer(_ player: OpenVideoPlayerView, didFail error: Error) {
    sink?(["event": "failed", "message": "\(error)"])
  }

  func openVideoPlayerDidHitPreviewLimit(_ player: OpenVideoPlayerView, watchURL: URL) {
    sink?(["event": "previewLimit", "url": watchURL.absoluteString])
  }
}

final class OpenVideoViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    OpenVideoPlatformView(
      frame: frame,
      viewId: viewId,
      args: args as? [String: Any] ?? [:],
      messenger: messenger
    )
  }
}
