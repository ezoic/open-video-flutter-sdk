import Flutter
import UIKit
#if canImport(OpenVideo)
import OpenVideo
#endif

public class OpenVideoFlutterSdkPlugin: NSObject, FlutterPlugin {
  private var isAttached = true

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "com.ezoic/open_video_flutter_sdk",
      binaryMessenger: registrar.messenger()
    )
    let instance = OpenVideoFlutterSdkPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    // Without publish, detachFromEngine is never called.
    registrar.publish(instance)
    registrar.register(
      OpenVideoViewFactory(messenger: registrar.messenger()),
      withId: "com.ezoic/open_video_flutter_sdk/player"
    )
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "configure":
      let args = call.arguments as? [String: Any]
      guard let domain = args?["domain"] as? String,
            !domain.trimmingCharacters(in: .whitespaces).isEmpty else {
        result(FlutterError(code: "configure", message: "domain is required", details: nil))
        return
      }
      // Detach only happens at engine teardown, so no Dart caller is left to answer.
      Task { @MainActor [weak self] in
        do {
          try await OpenVideo.configure(domain: domain)
          guard self?.isAttached == true else { return }
          result(nil)
        } catch {
          guard self?.isAttached == true else { return }
          result(FlutterError(code: "configure", message: "\(error)", details: nil))
        }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    isAttached = false
  }
}
