import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
    private var esimPlugin: EsimConnectPlugin?
    private var liveActivityBridge: FirstyLiveActivityBridge?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

        if let controller = window?.rootViewController as? FlutterViewController {
            let messenger = controller.binaryMessenger
            self.esimPlugin = EsimConnectPlugin(messenger: messenger)
            self.liveActivityBridge = FirstyLiveActivityBridge(messenger: messenger)
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
