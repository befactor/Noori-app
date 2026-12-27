import Flutter
import Speech
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // whether this phone turns speech in a language into words without sending the sound to Apple
    FlutterMethodChannel(name: "rabee/speech", binaryMessenger: engineBridge.applicationRegistrar.messenger())
      .setMethodCallHandler { call, result in
        guard call.method == "local", let language = call.arguments as? String else {
          return result(FlutterMethodNotImplemented)
        }
        result(SFSpeechRecognizer(locale: Locale(identifier: language))?.supportsOnDeviceRecognition ?? false)
      }
  }
}
