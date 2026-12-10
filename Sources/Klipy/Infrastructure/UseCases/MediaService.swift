//
//  MediaService.swift
//  KlipyiOS-demo
//
//  Created by Tornike Gomareli on 17.01.25.
//

import Foundation

public enum MediaService {
  case gif(GifServiceUseCase)
  case clip(ClipsServiceUseCase)
  case sticker(StickersServiceUseCase)
  case none
  
  public func fetchTrending(page: Int, perPage: Int, locale: String = "ka") async throws -> PaginatedDomain {
    switch self {
    case .gif(let service):
      let response = try await service.fetchTrending(page: page, perPage: perPage, locale: locale)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .clip(let service):
      let response = try await service.fetchTrending(page: page, perPage: perPage, locale: locale)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .sticker(let service):
      let response = try await service.fetchTrending(page: page, perPage: perPage, locale: locale)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .none:
      return PaginatedDomain(items: [], currentPage: page, perPage: perPage, hasNext: false, gridMeta: .init(itemMinWidth: 0, adMaxResizePercent: 0))
    }
  }
  
  public func fetchRecents(page: Int, perPage: Int) async throws -> PaginatedDomain {
    switch self {
    case .gif(let service):
      let response = try await service.fetchRecentItems(page: page, perPage: perPage)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .clip(let service):
      let response = try await service.fetchRecentItems(page: page, perPage: perPage)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .sticker(let service):
      let response = try await service.fetchRecentItems(page: page, perPage: perPage)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .none:
      return PaginatedDomain(items: [], currentPage: page, perPage: perPage, hasNext: false, gridMeta: .init(itemMinWidth: 0, adMaxResizePercent: 0))
    }
  }
  
  public func search(query: String, page: Int, perPage: Int, locale: String = "ka") async throws -> PaginatedDomain {
    switch self {
    case .gif(let service):
      let response = try await service.searchGifs(query: query, page: page, perPage: perPage, locale: locale)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .clip(let service):
      let response = try await service.searchClips(query: query, page: page, perPage: perPage, locale: locale)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .sticker(let service):
      let response = try await service.searchStickers(query: query, page: page, perPage: perPage, locale: locale)
      return PaginatedDomain(
        items: response.data.data.compactMap { $0.toDomain() },
        currentPage: response.data.currentPage,
        perPage: response.data.perPage,
        hasNext: response.data.hasNext,
        gridMeta: response.data.gridMeta
      )
    case .none:
      return PaginatedDomain(items: [], currentPage: page, perPage: perPage, hasNext: false, gridMeta: .init(itemMinWidth: 0, adMaxResizePercent: 0))
    }
  }
  
  /// - Parameter locale: `xx_YY` (e.g. `de_AT`); KLIPY falls back to `en_US` for locales it lacks.
  public func categories(locale: String) async throws -> Categories {
    switch self {
    case .gif(let service):
      return try await service.fetchCategories(locale: locale)
    case .clip(let service):
      return try await service.fetchCategories(locale: locale)
    case .sticker(let service):
      return try await service.fetchCategories(locale: locale)
    case .none:
      return .init(categories: [])
    }
  }
  

  public func trackView(slug: String) async throws -> FireAndForgetResponse {
    switch self {
    case .gif(let service): return try await service.trackView(slug: slug)
    case .clip(let service): return try await service.trackView(slug: slug)
    case .sticker(let service): return try await service.trackView(slug: slug)
    case .none: return .init(result: true)
    }
  }
  
  public func trackShare(slug: String) async throws -> FireAndForgetResponse {
    switch self {
    case .gif(let service): return try await service.trackShare(slug: slug)
    case .clip(let service): return try await service.trackShare(slug: slug)
    case .sticker(let service): return try await service.trackShare(slug: slug)
    case .none: return .init(result: true)
    }
  }
  
  public func hideFromRecent(slug: String) async throws -> FireAndForgetResponse {
    switch self {
    case .gif(let service): return try await service.hideFromRecent(slug: slug)
    case .clip(let service): return try await service.hideFromRecent(slug: slug)
    case .sticker(let service): return try await service.hideFromRecent(slug: slug)
    case .none: return .init(result: true)
    }
  }
  
  public func report(slug: String, reason: String) async throws -> FireAndForgetResponse {
    switch self {
    case .gif(let service): return try await service.reportGif(slug: slug, reason: reason)
    case .clip(let service): return try await service.reportClip(slug: slug, reason: reason)
    case .sticker(let service): return try await service.reportSticker(slug: slug, reason: reason)
    case .none: return .init(result: true)
    }
  }
}

