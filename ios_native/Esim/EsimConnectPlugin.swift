import Foundation
import UIKit
import CoreTelephony
import Flutter

/// Reconstructed native eSIM provisioning plugin matching `esim_connect.framework`
/// observed via REA (`EsimConnectPlugin`, `DeviceChecker`, `CompatibilityService`,
/// channels `esim_connect` and `esim_connect_events`, plus Apple iOS 17.4+
/// `https://esimsetup.apple.com/esim_qrcode_provisioning?carddata=` universal link).
@objc final class EsimConnectPlugin: NSObject, FlutterStreamHandler {
    static let methodChannelName = "esim_connect"
    static let eventChannelName = "esim_connect_events"

    private let methodChannel: FlutterMethodChannel
    private let eventChannel: FlutterEventChannel
    private var eventSink: FlutterEventSink?
    private let provisioning = CTCellularPlanProvisioning()

    // Observed in esim_connect.framework (`knownNonEsimIPads`, `oldestEsimIPadMajor`)
    private static let knownNonEsimIPads: Set<String> = [
        "iPad1,1", "iPad2,1", "iPad2,2", "iPad2,3", "iPad2,4", "iPad2,5", "iPad2,6", "iPad2,7",
        "iPad3,1", "iPad3,2", "iPad3,3", "iPad3,4", "iPad3,5", "iPad3,6",
        "iPad4,1", "iPad4,2", "iPad4,3", "iPad4,4", "iPad4,5", "iPad4,6", "iPad4,7", "iPad4,8", "iPad4,9",
        "iPad5,1", "iPad5,2", "iPad5,3", "iPad5,4",
        "iPad6,3", "iPad6,4", "iPad6,7", "iPad6,8", "iPad6,11", "iPad6,12",
        "iPad7,1", "iPad7,2", "iPad7,3", "iPad7,4", "iPad7,5", "iPad7,6"
    ]

    init(messenger: FlutterBinaryMessenger) {
        self.methodChannel = FlutterMethodChannel(
            name: Self.methodChannelName,
            binaryMessenger: messenger
        )
        self.eventChannel = FlutterEventChannel(
            name: Self.eventChannelName,
            binaryMessenger: messenger
        )
        super.init()
        self.methodChannel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
        self.eventChannel.setStreamHandler(self)
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "supportsEsimHardware", "checkCompatibility":
            result(buildCompatibilityReport())

        case "installEsim":
            guard let args = call.arguments as? [String: Any],
                  let smdpAddress = args["smdpAddress"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "smdpAddress is required", details: nil))
                return
            }
            let matchingId = args["matchingId"] as? String
            let oid = args["oid"] as? String
            let confirmationCode = args["confirmationCode"] as? String
            let iccid = args["iccid"] as? String
            let eid = args["eid"] as? String
            let method = args["installationMethod"] as? String ?? "coreTelephony"

            if method == "universalLink" {
                openAppleUniversalLink(smdpAddress: smdpAddress, matchingId: matchingId, result: result)
            } else {
                installViaCoreTelephony(
                    smdpAddress: smdpAddress,
                    matchingId: matchingId,
                    oid: oid,
                    confirmationCode: confirmationCode,
                    iccid: iccid,
                    eid: eid,
                    result: result
                )
            }

        case "openAppleEsimUniversalLink":
            let args = call.arguments as? [String: Any]
            let smdp = args?["smdpAddress"] as? String ?? ""
            let matchingId = args?["matchingId"] as? String
            openAppleUniversalLink(smdpAddress: smdp, matchingId: matchingId, result: result)

        case "openCellularSettings":
            if let url = URL(string: UIApplication.openSettingsURLString) {
                DispatchQueue.main.async {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }
            result(true)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func hardwareModelIdentifier() -> String {
        var sysinfo = utsname()
        uname(&sysinfo)
        return withUnsafePointer(to: &sysinfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(validatingUTF8: $0) ?? UIDevice.current.model
            }
        }
    }

    private func buildCompatibilityReport() -> [String: Any] {
        let modelId = hardwareModelIdentifier()
        let osVersion = ProcessInfo.processInfo.operatingSystemVersion
        let osStr = "\(osVersion.majorVersion).\(osVersion.minorVersion).\(osVersion.patchVersion)"
        let coreTelephonySupported = provisioning.supportsCellularPlan()
        let isKnownUnsupportedIPad = Self.knownNonEsimIPads.contains(modelId)
        let supportsUniversalLink = (osVersion.majorVersion > 17) ||
            (osVersion.majorVersion == 17 && osVersion.minorVersion >= 4)

        let networkInfo = CTTelephonyNetworkInfo()
        let activeRadios = networkInfo.serviceCurrentRadioAccessTechnology?.values.map { $0 } ?? []

        return [
            "supported": coreTelephonySupported && !isKnownUnsupportedIPad,
            "supportsCellularPlan": coreTelephonySupported,
            "supportsUniversalLink": supportsUniversalLink,
            "modelIdentifier": modelId,
            "deviceName": UIDevice.current.name,
            "osVersion": osStr,
            "osMajorVersion": osVersion.majorVersion,
            "activeRadioTechnologies": activeRadios,
            "recommendedMethod": supportsUniversalLink ? "universalLink" : "coreTelephony"
        ]
    }

    private func installViaCoreTelephony(
        smdpAddress: String,
        matchingId: String?,
        oid: String?,
        confirmationCode: String?,
        iccid: String?,
        eid: String?,
        result: @escaping FlutterResult
    ) {
        let request = CTCellularPlanProvisioningRequest()
        request.address = smdpAddress
        request.matchingID = matchingId
        request.oid = oid
        request.confirmationCode = confirmationCode
        request.iccid = iccid
        request.eid = eid

        emit(["status": "provisioning", "smdpAddress": smdpAddress])

        provisioning.addPlan(with: request) { [weak self] outcome in
            let statusStr: String
            switch outcome {
            case .success:
                statusStr = "success"
            case .fail:
                statusStr = "failed"
            case .unknown:
                statusStr = "unknown"
            @unknown default:
                statusStr = "unknown"
            }
            self?.emit(["status": statusStr, "smdpAddress": smdpAddress])
            DispatchQueue.main.async {
                result(["status": statusStr, "method": "coreTelephony"])
            }
        }
    }

    private func openAppleUniversalLink(
        smdpAddress: String,
        matchingId: String?,
        result: @escaping FlutterResult
    ) {
        let lpaString = "LPA:1$\(smdpAddress)$\(matchingId ?? "")"
        let encoded = lpaString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? lpaString
        let urlString = "https://esimsetup.apple.com/esim_qrcode_provisioning?carddata=\(encoded)"
        guard let url = URL(string: urlString) else {
            result(FlutterError(code: "INVALID_URL", message: "Could not encode eSIM universal link", details: nil))
            return
        }
        DispatchQueue.main.async { [weak self] in
            UIApplication.shared.open(url, options: [:]) { opened in
                self?.emit(["status": opened ? "opened_universal_link" : "failed", "lpa": lpaString])
                result(["status": opened ? "opened_universal_link" : "failed", "method": "universalLink"])
            }
        }
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    private func emit(_ payload: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(payload)
        }
    }
}
