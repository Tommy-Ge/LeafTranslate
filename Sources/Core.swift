import Foundation
import NaturalLanguage

enum Languages {
    static let names = [
        "en":"英语", "zh":"简体中文", "zh-TW":"繁体中文", "ja":"日语", "ko":"韩语",
        "es":"西班牙语", "fr":"法语", "de":"德语", "it":"意大利语", "ru":"俄语",
        "pt":"葡萄牙语", "ar-AE":"阿拉伯语", "en-GB":"英语（英国）", "nl":"荷兰语",
        "hi":"印地语", "id":"印尼语", "pl":"波兰语", "th":"泰语", "tr":"土耳其语",
        "uk":"乌克兰语", "vi":"越南语"
    ]
    static let priority = ["zh", "zh-TW", "en", "ja", "ko", "fr", "de", "es"]
    static func name(_ id: String) -> String {
        names[id] ?? Locale(identifier: "zh-Hans").localizedString(forIdentifier: id) ?? id
    }
    static func detect(_ input: String) -> String? {
        let sample = String(input.prefix(1500))
        guard sample.contains(where: { $0.isLetter }) else { return nil }
        if sample.unicodeScalars.allSatisfy({ $0.isASCII }) &&
            sample.filter({ $0.isLetter }).count < 5 { return "en" }
        guard let language = NLLanguageRecognizer.dominantLanguage(for: sample) else { return nil }
        switch language {
        case .simplifiedChinese: return "zh"
        case .traditionalChinese: return "zh-TW"
        case .arabic: return "ar-AE"
        default: return Locale.Language(identifier: language.rawValue).minimalIdentifier
        }
    }
    static func target(for source: String?, selection: String) -> String {
        if !selection.isEmpty { return selection }
        return source?.hasPrefix("zh") == true ? "en" : "zh"
    }
}

struct Entry: Identifiable {
    let id = UUID()
    let source: String
    let target: String
    let input: String
    let output: String
}

struct Recent {
    private(set) var items: [Entry] = []
    mutating func insert(_ entry: Entry) {
        items.removeAll { $0.input == entry.input && $0.source == entry.source && $0.target == entry.target }
        items.insert(entry, at: 0)
        items = Array(items.prefix(20))
    }
}

struct Job: Identifiable {
    let id = UUID()
    let source: String
    let target: String
    let text: String
    // Retain blank lines and indentation, even when a model normalizes whitespace.
    static func translate(_ input: String, line: (String) async throws -> String) async throws -> String {
        var output = [String]()
        for part in input.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n") {
            try Task.checkCancellation()
            let core = part.trimmingCharacters(in: .whitespacesAndNewlines)
            if let range = part.range(of: core), core.contains(where: \.isLetter) {
                let translated = try await line(core)
                output.append(String(part[..<range.lowerBound]) + translated + String(part[range.upperBound...]))
            } else {
                output.append(part)
            }
        }
        return output.joined(separator: "\n")
    }
}
