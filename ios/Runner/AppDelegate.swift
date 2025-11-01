import Flutter
import UIKit
// Optional: If you plan to use Google Maps on iOS, uncomment the import below
// and provide your API key in ios/Runner/Info.plist as the key
// `GOOGLE_MAPS_API_KEY`. Do NOT commit private keys.
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // If you added `GOOGLE_MAPS_API_KEY` to Info.plist, register it here so
    // the Google Maps SDK for iOS can authenticate. Example Info.plist entry:
    // <key>GOOGLE_MAPS_API_KEY</key>
    // <string>YOUR_API_KEY_HERE</string>
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_MAPS_API_KEY") as? String,
       !apiKey.isEmpty {
      GMSServices.provideAPIKey(apiKey)
    } else {
      // No API key found in Info.plist — maps may show a blank/gray map on iOS.
      // Keep this warning during development; remove in production if desired.
      NSLog("[Maps] GOOGLE_MAPS_API_KEY not found in Info.plist")
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
