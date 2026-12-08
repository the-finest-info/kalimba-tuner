import Foundation
import Testing

@testable import KalimbaTuner

private let stakeholder = URL(fileURLWithPath: #filePath)
  .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
  .appending(path: "specification/stakeholder")

@Test(arguments: ["kalimba-picture-bg", "splash-screen"])
func thePicturesAreTheStakeholdersFiles(name: String) throws {
  let bundled = try #require(AppResources.url(name, "png"))
  let original = stakeholder.appending(path: "\(name).png")
  #expect(try Data(contentsOf: bundled) == Data(contentsOf: original))
}

@Test func theImagesLoad() {
  #expect(AppResources.kalimbaPicture != nil)
  #expect(AppResources.splashScreen != nil)
}

@Test func the21TinesLieOnThePictureFromLeftToRight() throws {
  let geometry = try AppResources.tineGeometry()
  #expect(geometry.tines.map(\.position) == Array(1...21))
  for tine in geometry.tines {
    #expect(tine.left >= 0 && tine.right <= geometry.imageWidth)
    #expect(tine.top >= 0 && tine.tip <= geometry.imageHeight && tine.top < tine.tip)
  }
  for (left, right) in zip(geometry.tines, geometry.tines.dropFirst()) {
    #expect(left.right < right.left, "tines \(left.position) and \(right.position) overlap")
  }
}
