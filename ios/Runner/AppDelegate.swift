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
        let flavorChannel = FlutterMethodChannel(
            name: "flavor",
            binaryMessenger: engineBridge.applicationRegistrar.messenger()
        )
        flavorChannel.setMethodCallHandler { call, result in
            let flavor = Bundle.main.infoDictionary?["flavor"] as? String
            print(flavor ?? "")
            switch call.method {
            case "getFlavor":
                result(flavor)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }
}
