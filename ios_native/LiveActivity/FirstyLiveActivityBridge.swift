import Foundation
import Flutter

/// Native Live Activities bridge (`com.firsty.app/live_activities`) mirroring
/// Firsty's Dynamic Island / Lock Screen timer for Firsty Free & Comfort+/First Class sessions.
@objc final class FirstyLiveActivityBridge: NSObject {
    static let channelName = "com.firsty.app/live_activities"

    private let channel: FlutterMethodChannel
    private var activeSessionId: String?

    init(messenger: FlutterBinaryMessenger) {
        self.channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
        super.init()
        self.channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "startOrUpdateActivity":
            let args = call.arguments as? [String: Any]
            let tier = args?["tier"] as? String ?? "Firsty Free"
            let remainingSeconds = args?["remainingSeconds"] as? Int ?? 3600
            let country = args?["country"] as? String ?? "Global"
            activeSessionId = UUID().uuidString
            result([
                "active": true,
                "activityId": activeSessionId ?? "",
                "tier": tier,
                "remainingSeconds": remainingSeconds,
                "country": country
            ])

        case "endActivity":
            activeSessionId = nil
            result(["active": false])

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
