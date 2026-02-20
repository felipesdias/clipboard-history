import Foundation

struct ClipboardItem: Identifiable, Equatable, Codable {
    var id = UUID()
    let text: String
    let date: Date
    var isPinned: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, text, date, isPinned
    }
    
    init(text: String, date: Date, isPinned: Bool = false) {
        self.id = UUID()
        self.text = text
        self.date = date
        self.isPinned = isPinned
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        text = try container.decode(String.self, forKey: .text)
        date = try container.decode(Date.self, forKey: .date)
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
    }
}
