import AppKit
import Foundation
import TunerCore

/// The resources of the app (TS-3.2, TS-3.4), from the app bundle or the package.
enum AppResources {
  static func url(_ name: String, _ ext: String) -> URL? {
    ResourceLocator.url(forResource: name, withExtension: ext, fallback: .module)
  }

  static var kalimbaPicture: NSImage? {
    url("kalimba-picture-bg", "png").flatMap(NSImage.init(contentsOf:))
  }

  static var splashScreen: NSImage? {
    url("splash-screen", "png").flatMap(NSImage.init(contentsOf:))
  }

  static func tineGeometry() throws -> TineGeometry {
    guard let url = url("tine-geometry", "json") else { throw LayoutError.missingResource }
    return try JSONDecoder().decode(TineGeometry.self, from: Data(contentsOf: url))
  }
}

/// Where the tines are on the kalimba picture, in image pixels from the top left (TS-3.2).
struct TineGeometry: Decodable, Equatable {
  struct Tine: Decodable, Equatable, Identifiable {
    let position: Int
    /// The centre of the tine.
    let x: Double
    let width: Double
    /// Where the tine comes out of the bridge.
    let top: Double
    let tip: Double
    var id: Int { position }
    var left: Double { x - width / 2 }
    var right: Double { x + width / 2 }
  }

  let imageWidth: Double
  let imageHeight: Double
  let tines: [Tine]
}
