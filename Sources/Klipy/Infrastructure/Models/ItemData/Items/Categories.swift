//
//  Categories.swift
//  KlipyiOS-demo
//
//  Created by Tornike Gomareli on 13.01.25.
//

import Foundation

/// The `categories` response: `{"data": {"locale": "de_DE", "categories": [...]}}`.
public struct Categories: Decodable, Sendable {
  public let categories: [MediaCategoryItem]

  init(categories: [MediaCategoryItem]) {
    self.categories = categories
  }

  private enum CodingKeys: String, CodingKey { case data }
  private enum DataKeys: String, CodingKey { case categories }

  public init(from decoder: Decoder) throws {
    let data = try decoder.container(keyedBy: CodingKeys.self).nestedContainer(keyedBy: DataKeys.self, forKey: .data)
    categories = try data.decode([MediaCategoryItem].self, forKey: .categories)
  }
}

/// One KLIPY category: a localized label, the search term it stands for and a preview GIF.
public struct MediaCategoryItem: Decodable, Sendable, Hashable, Identifiable {
  public let category: String
  public let query: String
  public let previewURL: String

  public var id: String { query }

  private enum CodingKeys: String, CodingKey {
    case category, query
    case previewURL = "preview_url"
  }
}
