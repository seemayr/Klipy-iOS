import XCTest
@testable import Klipy

/// Answers with a categories response in the shape the live API sends and keeps the request URL.
private final class CategoriesURLProtocol: URLProtocol, @unchecked Sendable {
  nonisolated(unsafe) static var urls: [URL] = []

  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    Self.urls.append(request.url!)
    let body = #"""
    {"result": true, "data": {"locale": "de_DE", "categories": [
      {"category": "hallo", "query": "hallo", "preview_url": "https://static.klipy.com/a.gif"},
      {"category": "alles gute zum geburtstag", "query": "alles gute zum geburtstag", "preview_url": "https://static.klipy.com/b.gif"}
    ]}}
    """#
    let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    client?.urlProtocol(self, didLoad: Data(body.utf8))
    client?.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {}
}

final class CategoriesTests: XCTestCase {
  func testCategoriesDecodeTheLiveShapeAndSendTheLocale() async throws {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [CategoriesURLProtocol.self]
    CategoriesURLProtocol.urls = []
    let gifs = GifServiceUseCase(
      client: APIClient(session: URLSession(configuration: configuration)),
      baseURL: URL(string: "https://api.klipy.com/api/v1/test-key")!,
      customerId: "user"
    )

    let categories = try await MediaService.gif(gifs).categories(locale: "de_DE").categories

    XCTAssertEqual(categories.map(\.category), ["hallo", "alles gute zum geburtstag"])
    XCTAssertEqual(categories.last?.query, "alles gute zum geburtstag")
    XCTAssertEqual(categories.first?.previewURL, "https://static.klipy.com/a.gif")
    let url = try XCTUnwrap(CategoriesURLProtocol.urls.first)
    XCTAssertEqual(url.path, "/api/v1/test-key/gifs/categories")
    let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    XCTAssertTrue(queryItems.contains(URLQueryItem(name: "locale", value: "de_DE")))
  }
}
