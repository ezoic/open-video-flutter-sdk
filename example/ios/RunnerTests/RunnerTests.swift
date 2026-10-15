import Flutter
import UIKit
import XCTest

@testable import open_video_flutter_sdk

class RunnerTests: XCTestCase {

  func testUnknownMethodIsNotImplemented() {
    let plugin = OpenVideoFlutterSdkPlugin()
    let call = FlutterMethodCall(methodName: "getPlatformVersion", arguments: nil)
    let done = expectation(description: "result called")
    plugin.handle(call) { result in
      XCTAssertTrue((result as AnyObject) === (FlutterMethodNotImplemented as AnyObject))
      done.fulfill()
    }
    waitForExpectations(timeout: 1)
  }

  func testConfigureWithoutDomainFails() {
    let plugin = OpenVideoFlutterSdkPlugin()
    let call = FlutterMethodCall(methodName: "configure", arguments: ["domain": "  "])
    let done = expectation(description: "result called")
    plugin.handle(call) { result in
      let error = result as? FlutterError
      XCTAssertEqual(error?.code, "configure")
      XCTAssertEqual(error?.message, "domain is required")
      done.fulfill()
    }
    waitForExpectations(timeout: 1)
  }
}
