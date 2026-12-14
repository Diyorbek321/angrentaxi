import Flutter
import UIKit

/// iOS 27 UIScene lifecycle'ni qabul qilmagan ilovani ishga tushirmaydi
/// (`UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption` → SIGTRAP).
/// Flutter 3.32'da tayyor `FlutterSceneDelegate` yo'q (3.38+), shuning uchun
/// minimal o'zimizniki:
///
/// - Oyna va `FlutterViewController`ni Info.plist'dagi `UISceneStoryboardFile`
///   (`Main`) yaratadi.
/// - Scene rejimida `application(_:didFinishLaunchingWithOptions:)` paytida
///   oyna hali yo'q — plaginlar va native kanallar shu yerda, oyna paydo
///   bo'lgach ro'yxatdan o'tadi.
/// - `openURL` endi scene'ga keladi — plaginlar kutgan joyga (AppDelegate)
///   uzatiladi.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
    // FlutterAppDelegate va ba'zi plaginlar `appDelegate.window`ga tayanadi.
    appDelegate.window = window

    if let controller = window?.rootViewController as? FlutterViewController {
      appDelegate.attach(controller)
    }

    if let url = connectionOptions.urlContexts.first?.url {
      _ = appDelegate.application(UIApplication.shared, open: url, options: [:])
    }
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
    for context in URLContexts {
      _ = appDelegate.application(UIApplication.shared, open: context.url, options: [:])
    }
  }

  /// Backend har push'da `badge: 1` yuboradi — ilova ochilganda nishon tozalanadi.
  func sceneDidBecomeActive(_ scene: UIScene) {
    UIApplication.shared.applicationIconBadgeNumber = 0
  }
}
