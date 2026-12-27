import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let navigation = UINavigationController(rootViewController: ChatViewController())
        navigation.setNavigationBarHidden(true, animated: false)
        window.rootViewController = navigation
        window.backgroundColor = UIColor(white: 0.10, alpha: 1)
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}
