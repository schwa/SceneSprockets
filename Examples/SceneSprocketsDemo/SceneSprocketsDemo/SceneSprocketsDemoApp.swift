import SceneSprocketsDemoSupport
import SwiftUI

// A thin shell: the demos live in the Packages/SceneSprocketsDemoSupport package (also runnable from the command
// line as the scenesprockets-demos executable).
@main
struct SceneSprocketsDemoApp: App {
    #if os(iOS)
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    #endif

    var body: some Scene {
        SceneGraphDemosScene()
    }
}

#if os(iOS)
// Small screens, such as the iPhone Duo's exterior screen, are too narrow for the slides in portrait, so they are
// landscape only. Larger screens, such as its interior screen, turn freely.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        guard let screen = window?.windowScene?.screen, UIDevice.current.userInterfaceIdiom == .phone else {
            return .all
        }
        let shortSide = min(screen.bounds.width, screen.bounds.height)
        return shortSide < 600 ? .landscape : [.portrait, .landscape]
    }
}
#endif
