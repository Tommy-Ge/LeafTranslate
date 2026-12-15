import Foundation

@main struct CoreTests {
    static func main() async throws {
        precondition(Languages.detect("Good morning, how are you today?") == "en")
        precondition(Languages.detect("我想了解这座城市的历史。") == "zh")
        precondition(Languages.detect("こんにちは、今日はいい天気ですね。") == "ja")
        precondition(Languages.detect("123 🐱") == nil)
        precondition(Languages.target(for: "zh-TW", selection: "") == "en")
        precondition(Languages.target(for: "fr", selection: "") == "zh")
        precondition(Languages.target(for: "zh", selection: "ko") == "ko")
        let output = try await Job.translate("  one \r\n\n2\nthree\n") { $0.uppercased() }
        precondition(output == "  ONE \n\n2\nTHREE\n")
        var recent = Recent()
        for i in 0...21 {
            recent.insert(Entry(source:"en", target:"zh", input:String(i), output:"测试"))
        }
        precondition(recent.items.count == 20 && recent.items.last?.input == "2")
        recent.insert(Entry(source:"en", target:"zh", input:"2", output:"二"))
        precondition(recent.items.first?.output == "二" && recent.items.count == 20)
        print("10 checks passed")
    }
}
