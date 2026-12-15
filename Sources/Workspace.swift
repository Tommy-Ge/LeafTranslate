import SwiftUI
import Translation

private let green = Color(nsColor: NSColor(name: nil) { appearance in
    appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        ? NSColor(srgbRed: 0.39, green: 0.86, blue: 0.71, alpha: 1)
        : NSColor(srgbRed: 0.025, green: 0.43, blue: 0.345, alpha: 1)
})

struct Workspace: View {
    @Bindable var desk: Desk
    @State private var history = false
    @State private var copied = false
    @FocusState private var editing: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 10) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 42, height: 42)
                Text("叶译").font(.system(size: 23, weight: .bold))
                Text("LeafTranslate").font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                Spacer()
                Button { history.toggle() } label: {
                    Label("最近翻译", systemImage: "clock.arrow.circlepath")
                        .padding(.vertical, 8).padding(.horizontal, 12)
                        .background(.primary.opacity(0.05), in: Capsule())
                }
                .popover(isPresented: $history, arrowEdge: .bottom) { recentPanel }
            }
            HStack(spacing: 12) {
                pane(original: true)
                pane(original: false)
            }
            .overlay(alignment: .top) {
                Button { desk.swap() } label: {
                    Image(systemName: "arrow.left.arrow.right").font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(green).frame(width: 34, height: 34)
                        .background(.background, in: Circle())
                        .overlay(Circle().stroke(green.opacity(0.18)))
                        .shadow(color: .black.opacity(0.06), radius: 3, y: 2)
                }
                .padding(.top, 12).keyboardShortcut("s", modifiers: [.command, .shift])
                .help("交换语言和译文 ⇧⌘S").accessibilityLabel("交换语言")
            }
            HStack(spacing: 8) {
                if !desk.message.isEmpty {
                    Label(desk.message, systemImage: "exclamationmark.circle").foregroundStyle(.orange)
                } else if desk.job != nil {
                    ProgressView().controlSize(.small)
                    Text("正在翻译，首次使用可能需要下载语言包…")
                } else {
                    Image(systemName: "lock.fill").foregroundStyle(green)
                    Text("本机翻译").foregroundStyle(green).fontWeight(.medium)
                    Text("·  首次使用需下载语言包").foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    if desk.job != nil { desk.reset() } else { desk.start() }
                } label: {
                    HStack(spacing: 12) {
                        Text(desk.job == nil ? "翻译" : "取消").font(.system(size: 15, weight: .semibold))
                        Text("⌘ ↵").font(.system(size: 12, weight: .medium))
                            .padding(.vertical, 3).padding(.horizontal, 6)
                            .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 5))
                    }
                    .foregroundStyle(.white).frame(width: 134, height: 42)
                    .background(Color(red: 0.025, green: 0.43, blue: 0.345), in: RoundedRectangle(cornerRadius: 12))
                }.keyboardShortcut(.return, modifiers: .command)
            }
        }
        .padding(.horizontal, 24).padding(.bottom, 22).padding(.top, 8)
        .frame(minWidth: 670, minHeight: 385)
        .buttonStyle(.plain).tint(green)
        .background(green.opacity(0.028))
        .background {
            if let job = desk.job { SessionView(request: job, desk: desk).id(job.id) }
        }
        .onChange(of: desk.result) { copied = false }
        .task {
            editing = true
            let languages = await LanguageAvailability().supportedLanguages
            let ids = Set(languages.map(\.minimalIdentifier))
            if !ids.isEmpty {
                desk.choices = Languages.priority.filter(ids.contains) + ids.subtracting(Languages.priority).sorted()
            }
        }
    }

    @ViewBuilder func picker(original: Bool) -> some View {
        let current = original ? desk.source : desk.target
        let automatic = original ? "自动检测" : "智能互译"
        let title = current.isEmpty ? automatic : Languages.name(current)
        Menu {
            ForEach([""] + desk.choices, id: \.self) { value in
                Button {
                    desk.reset()
                    if original { desk.source = value } else { desk.target = value }
                } label: {
                    let label = value.isEmpty ? automatic : Languages.name(value)
                    if value == current { Label(label, systemImage: "checkmark") } else { Text(label) }
                }
                if value.isEmpty { Divider() }
            }
        } label: {
            HStack(spacing: 7) {
                Text(title).font(.system(size: 15, weight: .semibold))
                Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold))
            }.foregroundStyle(original ? Color.primary : green)
        }.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        if current.isEmpty {
            if original, let code = desk.detected {
                Text(Languages.name(code)).foregroundStyle(.secondary)
            } else if !original {
                Text(desk.detected == nil ? "中译英 · 其他译中" : Languages.name(desk.destination))
                    .foregroundStyle(.secondary)
            }
        }
    }

    func pane(original: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 9) {
                picker(original: original)
                Spacer(minLength: 4)
                if original && !desk.input.isEmpty {
                    Button {
                        desk.reset()
                        desk.input = ""
                        editing = true
                    } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                    .accessibilityLabel("清空原文").help("清空原文")
                }
            }
            .padding(.leading, original ? 20 : 28).padding(.trailing, original ? 28 : 20).frame(height: 58)
            Divider().opacity(0.62).padding(.horizontal, 18)
            ZStack(alignment: .topLeading) {
                if original {
                    if desk.input.isEmpty {
                        Text("输入或粘贴文字…").foregroundStyle(.secondary).padding(.leading, 5).allowsHitTesting(false)
                    }
                    TextEditor(text: Binding(get: { desk.input }, set: { text in
                        desk.reset()
                        desk.input = text
                    }))
                    .scrollContentBackground(.hidden).focusEffectDisabled().focused($editing)
                    .accessibilityLabel("原文")
                } else {
                    ScrollView {
                        Text(desk.result.isEmpty ? (desk.job == nil ? "译文将在这里显示" : "正在翻译…") : desk.result)
                            .foregroundStyle(desk.result.isEmpty ? Color.secondary : Color.primary)
                            .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 5)
                    }.id(desk.result)
                }
            }
            .font(.system(size: 18)).lineSpacing(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(15)
            HStack {
                if original {
                    Button { desk.paste(translate: false) } label: {
                        Label("粘贴", systemImage: "doc.on.clipboard")
                    }
                    Spacer()
                    Text("\(desk.input.count) 字符").monospacedDigit().foregroundStyle(.secondary)
                } else {
                    Spacer()
                    Button {
                        NSPasteboard.general.clearContents()
                        copied = NSPasteboard.general.setString(desk.result, forType: .string)
                    } label: {
                        Label(copied ? "已复制" : "复制译文", systemImage: copied ? "checkmark" : "doc.on.doc")
                    }
                    .disabled(desk.result.isEmpty).keyboardShortcut("c", modifiers: [.command, .shift])
                }
            }.foregroundStyle(green).padding(.horizontal, 20).frame(height: 49)
        }
        .frame(maxWidth: .infinity)
        .background(original ? Color(nsColor: .textBackgroundColor) :
                        (scheme == .dark ? Color(red: 0.105, green: 0.18, blue: 0.165) :
                            Color(red: 0.92, green: 0.97, blue: 0.95)),
                    in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(original ? Color.primary.opacity(0.11) : green.opacity(0.16)))
    }

    var recentPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("最近翻译").font(.headline)
                Spacer()
                Button("清空") { desk.recent = Recent() }.disabled(desk.recent.items.isEmpty)
            }
            if desk.recent.items.isEmpty { Text("暂无记录").padding(.vertical, 20) }
            else {
                ScrollView {
                    ForEach(desk.recent.items) { item in
                        Button {
                            desk.restore(item)
                            history = false
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(item.input).lineLimit(1).foregroundStyle(.secondary)
                                Text(item.output).lineLimit(2)
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        Divider()
                    }
                }.frame(height: 250)
            }
            Text("只保留最近 20 条，退出应用时清空。").font(.caption).foregroundStyle(.secondary)
        }.padding(18).frame(width: 320)
    }
}
