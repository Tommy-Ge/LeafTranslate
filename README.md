# 叶译 · LeafTranslate

一款免费的 Mac 桌面翻译工具。将文字贴进左栏，按 **⌘ Return**，在右栏查看译文。默认将中文译为英文，其他受支持的语言译为简体中文。也可以从两栏上方的菜单指定语言。

A free, native macOS translator built with SwiftUI, Natural Language and Apple Translation. The interface is in Simplified Chinese. No account, API key, subscription or third-party dependencies.

## 安装与使用

需要 **macOS 15 或更高版本**。支持 Apple 芯片和 Intel Mac。

1. 在 [Releases](https://github.com/Tommy-Ge/LeafTranslate/releases) 下载应用 ZIP，解压后将 LeafTranslate.app 拖入「应用程序」。发布版采用本地签名，未经 Apple 公证。若 macOS 拦截下载版，可按下方步骤从源码构建。
2. 打开叶译，输入或粘贴文字，按 ⌘ Return。首次翻译某组语言需要联网下载系统语言包。等下载完成后再试一次即可。已安装的语言包可离线使用。
3. 翻译短词或混合语言时，如果检测结果有误，点「自动检测」指定原文语言。要固定译文语言，点「智能互译」并选择目标语言。

| 操作 | 入口 |
| --- | --- |
| 翻译或取消 | ⌘ Return |
| 交换语言，将已有译文放入左栏 | ⇧ ⌘ S |
| 复制译文 | ⇧ ⌘ C |
| 翻译剪贴板文字 | 菜单栏叶子图标 → 翻译剪贴板 |
| 恢复本次运行的译文 | 最近翻译 → 点击记录 |
| 完全退出 | ⌘ Q |

## 本地处理

叶译调用 macOS 的翻译模型，逐行翻译，保留空行和缩进。应用没有自建服务器、遥测或第三方翻译接口。只有主动粘贴或选择「翻译剪贴板」时才读取剪贴板。最近 20 条翻译保存在内存里，关闭窗口后仍可从菜单栏打开，退出应用时清空。复制到系统剪贴板的内容由系统管理。

可选语言和可用语言对取决于当前系统。下载中断时请在系统设置中检查翻译语言，或稍后重试。相同语言或某些语言变体之间可能无法互译。模型逐行处理文本，跨行语境可能丢失。

## Build from source

Use a Mac with Xcode 16 or newer and the macOS 15 SDK or newer. Apple supplies the language models separately through macOS. The app does not bundle model weights.

```sh
git clone https://github.com/Tommy-Ge/LeafTranslate.git
cd LeafTranslate
make test
make
open build/LeafTranslate.app
```

Use `make ARCHS="arm64 x86_64" zip` for a universal, ad hoc signed archive at `build/LeafTranslate.zip`. The build generates the icon locally with AppKit.

## Contributing

Bug reports and pull requests are welcome. Include the macOS version, language pair and a non-sensitive sample. Run `make test` for language detection, target selection, line formatting and recent translations. For UI changes, check first-use downloads, cancellation, language swapping and clipboard actions on a Mac.

[MIT License](LICENSE) · Tommy-Ge
