import Foundation

enum WhimType: String, Codable {
    case inward
    case outward
}

struct Whim: Identifiable, Codable {
    let id: String
    let text: String
    let type: WhimType
    let illustration: String
    let activeText: String
    let notePlaceholder: String
}
