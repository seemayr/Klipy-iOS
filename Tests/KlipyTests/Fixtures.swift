import Foundation

enum Fixtures {
  static func file(width: Int, height: Int) -> [String: Any] {
    let meta: [String: Any] = ["url": "https://static.klipy.com/x.gif", "width": width, "height": height, "size": 1000]
    let formats: [String: Any] = ["gif": meta, "webp": meta, "mp4": meta]
    return ["hd": formats, "md": formats, "sm": formats, "xs": formats]
  }

  static func gif(id: Int, width: Int = 220, height: Int = 220) -> [String: Any] {
    [
      "id": id,
      "slug": "gif-\(id)",
      "title": "GIF \(id)",
      "type": "gif",
      "blur_preview": "data:image/jpeg;base64,AAAA",
      "file": file(width: width, height: height)
    ]
  }

  static func page(_ items: [[String: Any]], page: Int = 1, hasNext: Bool = false) throws -> Data {
    try JSONSerialization.data(withJSONObject: [
      "result": true,
      "data": [
        "data": items,
        "current_page": page,
        "per_page": 25,
        "has_next": hasNext,
        "meta": ["item_min_width": 80, "ad_max_resize_percent": 10]
      ]
    ])
  }
}
