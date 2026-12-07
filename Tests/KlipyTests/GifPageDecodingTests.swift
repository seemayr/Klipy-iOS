import XCTest
@testable import Klipy

final class GifPageDecodingTests: XCTestCase {
  private func decodeItems(_ items: [[String: Any]]) throws -> [MediaDomainModel] {
    let response = try JSONDecoder().decode(AnyResponse<GifItem>.self, from: Fixtures.page(items))
    return response.data.data.compactMap { $0.toDomain() }
  }

  func testValidItemsAreDecoded() throws {
    let items = try decodeItems([Fixtures.gif(id: 1), Fixtures.gif(id: 2)])

    XCTAssertEqual(items.map(\.id), [1, 2])
  }

  func testItemWithMissingFormatIsSkippedAndSiblingsSurvive() throws {
    var broken = Fixtures.gif(id: 2)
    var file = Fixtures.file(width: 220, height: 220)
    file["hd"] = ["gif": ["url": "https://static.klipy.com/x.gif", "width": 220, "height": 220, "size": 1000]]
    broken["file"] = file

    let items = try decodeItems([Fixtures.gif(id: 1), broken, Fixtures.gif(id: 3)])

    XCTAssertEqual(items.map(\.id), [1, 3])
  }

  func testItemWithoutSlugIsSkippedAndSiblingsSurvive() throws {
    var broken = Fixtures.gif(id: 2)
    broken["slug"] = nil

    let items = try decodeItems([Fixtures.gif(id: 1), broken, Fixtures.gif(id: 3)])

    XCTAssertEqual(items.map(\.id), [1, 3])
  }

  func testAdWithoutSizeIsSkippedAndSiblingsSurvive() throws {
    let brokenAd: [String: Any] = ["type": "ad", "content": "<html></html>"]

    let items = try decodeItems([Fixtures.gif(id: 1), brokenAd, Fixtures.gif(id: 3)])

    XCTAssertEqual(items.map(\.id), [1, 3])
  }
}
