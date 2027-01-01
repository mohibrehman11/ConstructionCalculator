import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let channelName = "com.primebuild.constructioncalculator/actions"
  private let storageQueue = DispatchQueue(label: "com.primebuild.storage", qos: .utility)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: Self.channelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handleMethodCall(call, result: result)
    }
  }

  private func storageFileURL() -> URL? {
    let fm = FileManager.default
    guard let dir = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
      return nil
    }
    try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir.appendingPathComponent("primebuild_state.json")
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]

    switch call.method {
    case "readStorage":
      storageQueue.async { [weak self] in
        var content: String?
        if let url = self?.storageFileURL(), FileManager.default.fileExists(atPath: url.path) {
          content = try? String(contentsOf: url, encoding: .utf8)
        }
        DispatchQueue.main.async { result(content) }
      }

    case "writeStorage":
      let content = args["content"] as? String ?? ""
      storageQueue.async { [weak self] in
        var ok = false
        if let url = self?.storageFileURL() {
          do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            ok = true
          } catch {
            ok = false
          }
        }
        DispatchQueue.main.async { result(ok) }
      }

    case "getDeviceRegion":
      let locale = Locale.current
      let country = (locale.regionCode ?? "").uppercased()
      let currency = (locale.currencyCode ?? "").uppercased()
      let tz = TimeZone.current.identifier
      result([
        "simCountry": "",
        "networkCountry": "",
        "localeCountry": country,
        "country": country,
        "currencyCode": currency,
        "timezone": tz,
      ])

    case "shareText":
      let text = args["text"] as? String ?? ""
      guard let rootVC = topViewController() else {
        result(false)
        return
      }
      let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
      if let popover = activityVC.popoverPresentationController {
        popover.sourceView = rootVC.view
        popover.sourceRect = CGRect(
          x: rootVC.view.bounds.midX,
          y: rootVC.view.bounds.midY,
          width: 0,
          height: 0
        )
      }
      rootVC.present(activityVC, animated: true)
      result(true)

    case "sendEmail":
      let to = args["to"] as? String ?? ""
      let subject = args["subject"] as? String ?? ""
      let body = args["body"] as? String ?? ""
      var components = URLComponents()
      components.scheme = "mailto"
      components.path = to
      components.queryItems = [
        URLQueryItem(name: "subject", value: subject),
        URLQueryItem(name: "body", value: body),
      ]
      if let url = components.url, UIApplication.shared.canOpenURL(url) {
        UIApplication.shared.open(url)
        result(true)
      } else {
        result(false)
      }

    case "openStore", "openMoreApps":
      let urlStr = args["url"] as? String
        ?? "https://play.google.com/store/apps/details?id=com.primebuild.constructioncalculator"
      if let url = URL(string: urlStr), UIApplication.shared.canOpenURL(url) {
        UIApplication.shared.open(url)
        result(true)
      } else {
        result(false)
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let keyWindow = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
    var top = keyWindow?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
