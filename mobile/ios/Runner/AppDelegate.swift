import Flutter
import UIKit

/// نقطة دخول iOS — مندوب تطبيق Flutter قياسي، بدون كود أصلي إضافي.
/// iOS entry point — a standard Flutter app delegate, no extra native code.
@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

