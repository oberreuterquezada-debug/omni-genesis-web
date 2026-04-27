import UIKit
import Flutter
import GoogleMaps // INYECCIÓN CRÍTICA PARA CAPA 3

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // INICIALIZACIÓN DEL MOTOR GPS
    GMSServices.provideAPIKey("AIzaSyD9MZYBJbi4IfYCQY75pfUuI9zCwt5NkfU") 
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
