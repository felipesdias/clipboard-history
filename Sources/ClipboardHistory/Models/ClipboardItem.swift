import Foundation

struct ClipboardItem: Identifiable, Equatable, Codable {
    var id = UUID()
    let text: String
    let date: Date
    var isPinned: Bool = false
    var isHidden: Bool = false
    var customLabel: String?
    var imagePath: String?
    
    enum CodingKeys: String, CodingKey {
        case id, text, date, isPinned, isHidden, customLabel, imagePath
    }
    
    init(text: String, date: Date, isPinned: Bool = false, isHidden: Bool = false, customLabel: String? = nil, imagePath: String? = nil) {
        self.id = UUID()
        self.text = text
        self.date = date
        self.isPinned = isPinned
        self.isHidden = isHidden
        self.customLabel = customLabel
        self.imagePath = imagePath
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        text = try container.decodeIfPresent(String.self, forKey: .text) ?? ""
        date = try container.decode(Date.self, forKey: .date)
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isHidden = try container.decodeIfPresent(Bool.self, forKey: .isHidden) ?? false
        customLabel = try container.decodeIfPresent(String.self, forKey: .customLabel)
        imagePath = try container.decodeIfPresent(String.self, forKey: .imagePath)
    }
}
