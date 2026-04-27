import Foundation

enum LocalizationLanguage: String, Codable, CaseIterable, Identifiable {
    case english
    case serbian
    case german
    case french
    case spanish

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .serbian: return "Serbian"
        case .german: return "German"
        case .french: return "French"
        case .spanish: return "Spanish"
        }
    }

    var localeCode: String {
        switch self {
        case .english: return "en"
        case .serbian: return "sr"
        case .german: return "de"
        case .french: return "fr"
        case .spanish: return "es"
        }
    }
}

struct LocalizedCopy: Codable, Hashable, Identifiable {
    var id: UUID
    var language: LocalizationLanguage
    var titleText: String
    var subtitleText: String

    init(
        id: UUID = UUID(),
        language: LocalizationLanguage,
        titleText: String,
        subtitleText: String
    ) {
        self.id = id
        self.language = language
        self.titleText = titleText
        self.subtitleText = subtitleText
    }
}
