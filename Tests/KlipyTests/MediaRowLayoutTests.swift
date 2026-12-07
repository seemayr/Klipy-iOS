import XCTest
@testable import Klipy

final class MediaRowLayoutTests: XCTestCase {
  private let rowHeight: CGFloat = 120
  private let maxWidth: CGFloat = 377

  /// Square items are 120 pt wide at the base row height, so three fit into 377 pt.
  private func squareItems(_ count: Int) throws -> [MediaDomainModel] {
    let items = (0..<count).map { Fixtures.gif(id: $0 + 1) }
    let response = try JSONDecoder().decode(AnyResponse<GifItem>.self, from: Fixtures.page(items))
    return response.data.data.compactMap { $0.toDomain() }
  }

  func testNoItemsProduceNoRows() throws {
    XCTAssertTrue(try squareItems(0).asRows(withHeight: rowHeight, maxWidth: maxWidth).isEmpty)
  }

  func testSingleItemIsShownAtBaseHeight() throws {
    let rows = try squareItems(1).asRows(withHeight: rowHeight, maxWidth: maxWidth)

    XCTAssertEqual(rows.map(\.row.count), [1])
    XCTAssertEqual(try XCTUnwrap(rows.first).possibleHeight(withWidth: maxWidth), rowHeight, accuracy: 0.01)
  }

  func testExactlyFullLastRowIsShown() throws {
    let rows = try squareItems(3).asRows(withHeight: rowHeight, maxWidth: 360)

    XCTAssertEqual(rows.map(\.row.count), [3])
    XCTAssertEqual(try XCTUnwrap(rows.first).possibleHeight(withWidth: 360), rowHeight, accuracy: 0.01)
  }

  func testTrailingItemsAfterFullRowsAreShown() throws {
    let rows = try squareItems(7).asRows(withHeight: rowHeight, maxWidth: maxWidth)

    XCTAssertEqual(rows.map(\.row.count), [3, 3, 1])
  }

  func testFullRowsFillTheWidthAndTheLastRowKeepsBaseHeight() throws {
    let rows = try squareItems(4).asRows(withHeight: rowHeight, maxWidth: maxWidth)

    XCTAssertEqual(rows.map(\.row.count), [3, 1])
    XCTAssertEqual(try XCTUnwrap(rows.first).possibleHeight(withWidth: maxWidth), rowHeight * maxWidth / 360, accuracy: 0.01)
    XCTAssertEqual(try XCTUnwrap(rows.last).possibleHeight(withWidth: maxWidth), rowHeight, accuracy: 0.01)
  }
}
