import XCTest
@testable import Klipy

/// Answers every request with `{"result":true}` and keeps what was sent.
private final class ShareCaptureURLProtocol: URLProtocol, @unchecked Sendable {
  nonisolated(unsafe) static var bodies: [[String: Any]] = []

  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    var body = Data()
    if let stream = request.httpBodyStream {
      stream.open()
      var buffer = [UInt8](repeating: 0, count: 4096)
      while stream.hasBytesAvailable {
        let count = stream.read(&buffer, maxLength: buffer.count)
        guard count > 0 else { break }
        body.append(buffer, count: count)
      }
      stream.close()
    }
    Self.bodies.append((try? JSONSerialization.jsonObject(with: body)) as? [String: Any] ?? [:])

    let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    client?.urlProtocol(self, didLoad: Data(#"{"result":true}"#.utf8))
    client?.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {}
}

final class GifAPITests: XCTestCase {
  private var gifs: GifServiceUseCase!

  override func setUp() {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [ShareCaptureURLProtocol.self]
    ShareCaptureURLProtocol.bodies = []
    gifs = GifServiceUseCase(
      client: APIClient(session: URLSession(configuration: configuration)),
      baseURL: URL(string: "https://api.klipy.com/api/v1/test-key")!,
      customerId: "user"
    )
  }

  func testShareAfterSearchSendsTheSearchTerm() async throws {
    _ = try await gifs.trackShare(slug: "gif-1", searchTerm: "hola")

    let body = try XCTUnwrap(ShareCaptureURLProtocol.bodies.first)
    XCTAssertEqual(body["q"] as? String, "hola")
    XCTAssertEqual(body["customer_id"] as? String, "user")
  }

  func testShareFromTrendingSendsNoSearchTerm() async throws {
    _ = try await gifs.trackShare(slug: "gif-1", searchTerm: "")

    let body = try XCTUnwrap(ShareCaptureURLProtocol.bodies.first)
    XCTAssertNil(body["q"])
    XCTAssertEqual(body["customer_id"] as? String, "user")
  }
}
