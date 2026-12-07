import Foundation

private let adIframeQueryName = "ad-iframe"
private let adIframeQueryValue = "1"

/// Request logging for debug builds only: the URL carries the app key and responses are large.
private func log(_ message: @autoclosure () -> String) {
  #if DEBUG
  print(message())
  #endif
}

public enum APIError: Error {
  case invalidURL
  case noData
  case decodingError(Error)
  case networkError(Error)
  case httpError(statusCode: Int, data: Data?)
  case unknown
}

public protocol APIClientProtocol {
  func request<T: Decodable>(_ endpoint: APIEndpoint, baseURL: URL) async throws -> T
}

public class APIClient: APIClientProtocol {
  private let session: URLSession
  private let decoder: JSONDecoder
  
  public init(session: URLSession = .shared, decoder: JSONDecoder = .init()) {
    self.session = session
    self.decoder = decoder
  }
  
  public func request<T: Decodable>(_ endpoint: APIEndpoint, baseURL: URL) async throws -> T {
    log("🚀 Starting API request to \(endpoint.method.rawValue) \(endpoint.path)")
    
    let request = try await buildRequest(for: endpoint, baseURL: baseURL)
    
    do {
      log("🌐 Sending request to: \(request.url?.absoluteString ?? "unknown URL")")
      let (data, response) = try await session.data(for: request)
      log("📊 Received response data: \(data.count) bytes")
      
      guard let httpResponse = response as? HTTPURLResponse else {
        log("⚠️ Response is not HTTPURLResponse")
        throw APIError.unknown
      }
      
      log("📡 HTTP Status Code: \(httpResponse.statusCode)")
      
      guard (200...299).contains(httpResponse.statusCode) else {
        log("❌ HTTP Error - Status Code: \(httpResponse.statusCode)")
        log("❌ Error Response Body: \(String(decoding: data, as: UTF8.self))")
        throw APIError.httpError(statusCode: httpResponse.statusCode, data: data)
      }
      
      do {
        log("📄 Raw JSON Response: \(String(decoding: data, as: UTF8.self))")
        
        let decoded = try decoder.decode(T.self, from: data)
        log("✅ Successfully decoded response of type: \(T.self)")
        return decoded
      } catch {
        log("⚠️ Decoding Error: \(error)")
        log("🔍 Failed to decode JSON: \(String(decoding: data, as: UTF8.self))")
        throw APIError.decodingError(error)
      }
    } catch let error as APIError {
      log("🚨 API Error: \(error)")
      throw error
    } catch {
      log("🌐 Network Error: \(error.localizedDescription)")
      log("🔍 Error Details: \(error)")
      throw APIError.networkError(error)
    }
  }
  
  private func buildRequest(for endpoint: APIEndpoint, baseURL: URL) async throws -> URLRequest {
    log("🔨 Building request for endpoint: \(endpoint.path)")
    log("🏠 Base URL: \(baseURL.absoluteString)")
    
    guard var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: true) else {
      log("❌ Failed to create URL components")
      throw APIError.invalidURL
    }
    
    var parameters = endpoint.parameters ?? [:]
    if !parameters.isEmpty {
      log("📦 Original parameters: \(parameters)")
    }
    
    if endpoint.encoding == .url {
      parameters = await parameters.withAdParameters()
      log("📦 Parameters with ads: \(parameters)")
      components.queryItems = parameters.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
      log("🔗 Query items set: \(components.queryItems?.count ?? 0) items")
    }

    components.appendQueryItemIfNeeded(name: adIframeQueryName, value: adIframeQueryValue)
    
    guard let url = components.url else {
      log("❌ Failed to construct URL from components")
      throw APIError.invalidURL
    }
    
    log("🔗 Final URL: \(url.absoluteString)")
    
    var request = URLRequest(url: url)
    request.httpMethod = endpoint.method.rawValue
    log("📋 HTTP Method: \(endpoint.method.rawValue)")
    
    let userAgent = await UserAgentManager.shared.userAgent
    if !userAgent.isEmpty {
      log("👀 USER AGENT: \(userAgent)")
      request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
    } else {
      log("👀 USER AGENT EMPTY")
    }
    
    if endpoint.encoding == .json, let parameters = endpoint.parameters {
      let parametersWithAds = await parameters.withAdParameters()
      log("📦 JSON Body parameters: \(parametersWithAds)")
      
      request.httpBody = try JSONSerialization.data(withJSONObject: parametersWithAds)
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      
      
      log("📝 Request Body: \(String(decoding: request.httpBody ?? Data(), as: UTF8.self))")
    }
    
    endpoint.headers?.forEach { key, value in
      request.setValue(value, forHTTPHeaderField: key)
      log("📋 Header set: \(key) = \(value)")
    }
    
    log("📋 All request headers: \(request.allHTTPHeaderFields ?? [:])")
    
    return request
  }
}

private extension URLComponents {
  mutating func appendQueryItemIfNeeded(name: String, value: String) {
    var items = self.queryItems ?? []
    guard !items.contains(where: { $0.name == name }) else {
      return
    }

    items.append(URLQueryItem(name: name, value: value))
    self.queryItems = items
  }
}
