# MelismaKit for iOS

MelismaKit 是面向 iPhone 和 iPad 的原生歌词动画组件，呈现 Apple Music 风格的逐字高亮和弹簧滚动。它根据播放器的当前时间渲染 TTML 歌词，可接入 SwiftUI 或 UIKit。

[macOS 版](https://github.com/kmgcc/melismakit) | [接入指南](Documentation/INTEGRATION.md)

<img src="Documentation/images/playback.gif" width="340" alt="MelismaKit 播放预览，展示逐字高亮、滚动和对唱">

## 功能

- **歌词动画**：逐字高亮、弹簧滚动、非焦点行模糊、长音辉光和间奏点。
- **歌词排版**：支持对唱、伴唱、翻译、罗马音和 Ruby 注音。
- **播放交互**：轻点歌词跳转到对应时间，拖动浏览，长按复制。
- **样式定制**：可调整字体、颜色、对齐方式和动画参数。

<details>
<summary>查看更多效果</summary>

| Ruby 注音 | 伴唱 |
| --- | --- |
| <img src="Documentation/images/ruby.png" width="220" alt="日文歌词的注音、翻译与罗马音"> | <img src="Documentation/images/background-vocals.png" width="220" alt="主歌词下方的伴唱"> |

</details>

## 安装

支持 iOS / iPadOS 18 及以上，需要 Swift 6.1 或更新的工具链。

在 Xcode 中打开 **File → Add Package Dependencies…**，输入 `https://github.com/kmgcc/melismakit-ios.git`，选择 `main` 分支。UIKit 项目添加 `MelismaKit`，SwiftUI 项目同时添加 `MelismaKitSwiftUI`。

## 快速接入

将 TTML 数据传给 `LyricsView.load(ttml:)`，再用 `synchronize(time:playing:)` 同步播放进度。完整示例和跳转回调见[接入指南](Documentation/INTEGRATION.md)。

[配置参考](Documentation/CONFIGURATION.md) | [完整文档](Documentation/README.md) | [变更记录](CHANGELOG.md)

## 许可证

[AGPL 3.0](LICENSE) | [第三方归属](NOTICE)
