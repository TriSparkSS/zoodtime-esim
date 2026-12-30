import Flutter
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
    let channel = FlutterMethodChannel(
      name: "com.zoodesimnew/esim",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "canInstallDirectly":
        if #available(iOS 17.4, *) {
          result(true)
        } else {
          result(false)
        }
      case "install":
        guard let args = call.arguments as? [String: Any],
              let code = args["activationCode"] as? String,
              !code.isEmpty else {
          result(FlutterError(code: "invalid", message: "Missing activation code", details: nil))
          return
        }
        self.openAppleEsimSetup(activationCode: code, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func openAppleEsimSetup(activationCode: String, result: @escaping FlutterResult) {
    if #unavailable(iOS 17.4) {
      result(FlutterError(code: "unavailable", message: "iOS 17.4 or later is required", details: nil))
      return
    }
    var allowed = CharacterSet.urlQueryAllowed
    allowed.remove(charactersIn: ":/?#[]@!$&'()*+,;=")
    guard let encoded = activationCode.addingPercentEncoding(withAllowedCharacters: allowed),
          let url = URL(string: "https://esimsetup.apple.com/esim_qrcode_provisioning?carddata=\(encoded)") else {
      result(FlutterError(code: "invalid", message: "Could not build eSIM setup URL", details: nil))
      return
    }
    UIApplication.shared.open(url, options: [:]) { success in
      if success {
        result(true)
      } else {
        result(FlutterError(code: "failed", message: "Could not open Apple eSIM setup", details: nil))
      }
    }
  }
}
