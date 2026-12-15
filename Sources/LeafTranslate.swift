import SwiftUI
import Translation

@MainActor @Observable
final class Desk {
    var input = ""
    var source = ""
    var target = ""
    var recent = Recent()
    var result = ""
    var message = ""
    var job: Job?
    var choices = Languages.priority
    var detected: String? { source.isEmpty ? Languages.detect(input) : source }
    var destination: String { Languages.target(for: detected, selection: target) }

    func reset() {
        job = nil
        result = ""
        message = ""
    }

    func start() {
        reset()
        guard !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            message = "请先输入文字。"
            return
        }
        guard let from = detected, choices.contains(from) else {
            message = "无法确定原文语言，请手动选择。"
            return
        }
        let to = destination
        guard from != to else {
            message = "两边语言相同，请更换目标语言。"
            return
        }
        job = Job(source: from, target: to, text: input)
    }

    func finish(_ request: Job, output: String?, error: String = "") {
        guard job?.id == request.id else { return }
        job = nil
        message = error
        guard let output else { return }
        result = output
        recent.insert(Entry(source: request.source, target: request.target, input: request.text, output: output))
    }

    func paste(translate: Bool) {
        guard let text = NSPasteboard.general.string(forType: .string), !text.isEmpty else {
            message = "剪贴板里没有文字。"
            return
        }
        reset()
        input = text
        if translate { start() }
    }

    func swap() {
        let from = detected ?? (destination == "en" ? "zh" : "en")
        let to = destination
        if !result.isEmpty { input = result }
        source = to
        target = from
        reset()
    }

    func restore(_ entry: Entry) {
        reset()
        source = entry.source
        target = entry.target
        input = entry.input
        result = entry.output
    }
}

struct SessionView: View {
    let request: Job
    let desk: Desk
    var body: some View {
        let from = Locale.Language(identifier: request.source)
        let to = Locale.Language(identifier: request.target)
        Color.clear.frame(width: 1, height: 1)
            .translationTask(source: from, target: to) { session in
                do {
                    let status = await LanguageAvailability().status(from: from, to: to)
                    try Task.checkCancellation()
                    if status == .unsupported {
                        desk.finish(request, output: nil, error: "系统暂不支持这组语言，请更换语言。")
                        return
                    }
                    if status == .supported {
                        try await session.prepareTranslation()
                    }
                    let translated = try await Job.translate(request.text) { text in
                        try await session.translate(text).targetText
                    }
                    desk.finish(request, output: translated)
                } catch {
                    desk.finish(request, output: nil, error: "翻译未完成。请确认语言包已下载，再重试。")
                }
            }
    }
}

@main struct LeafTranslate: App {
    @State private var desk = Desk()
    @Environment(\.openWindow) private var openWindow

    func show() {
        openWindow(id: "desk")
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first { $0.canBecomeMain }?.makeKeyAndOrderFront(nil)
    }

    var body: some Scene {
        Window("叶译", id: "desk") {
            Workspace(desk: desk)
                .onDisappear { desk.job = nil }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 850, height: 485)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("打开叶译") { show() }.keyboardShortcut("n")
            }
        }
        MenuBarExtra("叶译", systemImage: "leaf") {
            Button("打开叶译") { show() }
            Button("翻译剪贴板") {
                show()
                desk.paste(translate: true)
            }
            Divider()
            Button("退出叶译") { NSApp.terminate(nil) }
        }
    }
}
