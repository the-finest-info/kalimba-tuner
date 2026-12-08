import SwiftUI
import TunerAudio
import TunerCore

/// The macOS app.
struct KalimbaTunerApp: App {
  private let content = AppContent.load()

  var body: some Scene {
    WindowGroup("Kalimba Tuner") {
      Group {
        if let content {
          RootView(
            model: content.model, picture: content.picture, geometry: content.geometry,
            splash: AppResources.splashScreen
          )
          .task { await content.model.start() }
        } else {
          Text("The app is incomplete: a resource is missing.")
            .padding()
        }
      }
      .frame(minWidth: 1000, minHeight: 620)
    }
    Settings {
      if let content {
        SettingsView(model: content.model)
      }
    }
  }
}

/// What the views need, loaded once.
@MainActor
struct AppContent {
  let model: AppModel
  let picture: NSImage
  let geometry: TineGeometry

  static func load() -> AppContent? {
    let configuration = TunerConfiguration.default
    guard let layout = try? KalimbaLayout.bundled(),
      let geometry = try? AppResources.tineGeometry(),
      let picture = AppResources.kalimbaPicture
    else { return nil }
    let model = AppModel(
      layout: layout, configuration: configuration,
      settings: AppSettings(store: UserDefaultsStore(), configuration: configuration),
      tonePlayer: TonePlayer(configuration: configuration),
      makeSource: { MicrophoneSource(deviceUID: $0, bufferSize: configuration.windowSize / 4) },
      listDevices: AudioInputDevices.all, requestPermission: MicrophonePermission.request)
    return AppContent(model: model, picture: picture, geometry: geometry)
  }
}
