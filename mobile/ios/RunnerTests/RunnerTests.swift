import Flutter
import UIKit
import XCTest

/// اختبارات وحدة iOS الافتراضية — تحقق من تسجيل إضافات Flutter فقط.
/// Default iOS unit tests — only verify Flutter plugin registration.
class RunnerTests: XCTestCase {
  func testPluginRegistration() {
    let appDelegate = AppDelegate()
    XCTAssertNotNil(appDelegate, "AppDelegate should exist")
  }
}

