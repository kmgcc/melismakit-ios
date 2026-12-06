# MelismaKit for iOS

> [!IMPORTANT]
> **本仓库已合并至主仓库 [kmgcc/melismakit](https://github.com/kmgcc/melismakit)（自 `v0.5.0` 起）。**
>
> `MelismaKit` 现已作为统一的跨平台 Swift Package 同时支持 macOS 15 与 iOS / iPadOS 18，后续更新与维护全部在主仓库进行。新项目或迁移升级请直接依赖 `https://github.com/kmgcc/melismakit.git`（`0.5.0` 及以上版本），模块名 `MelismaKit` 与 `MelismaKitSwiftUI` 保持不变。

MelismaKit 是面向 iPhone 和 iPad 的原生歌词动画组件，支持 SwiftUI 和 UIKit。给它一份 TTML 歌词和当前播放时间，就能显示随音乐滚动的歌词。

它以像素级还原 Apple Music 的逐行跟随效果为目标。字体、字号、颜色和对齐方式可自定义。当前行的位置、滚动时长和回弹幅度也能单独调整。

[统一主仓库（macOS / iOS）](https://github.com/kmgcc/melismakit) | [接入指南](Documentation/INTEGRATION.md)

<img src="Documentation/images/playback-preview.webp" width="688" alt="两首歌的歌词截图，展示逐字高亮、对唱和中文翻译">

<img src="Documentation/images/playback.gif" width="688" alt="两首歌的并排歌词播放预览">

## 功能

- **逐字与逐行高亮**：有逐字计时时，高亮随演唱推进。只有行级计时时，整行随进度高亮。
- **滚动与动效**：当前行用弹簧动画滚入焦点，非焦点行可模糊，长音有辉光，演唱间隙可显示间奏点。
- **多声部与多语言**：对唱可分列两侧，伴唱跟随主句。支持翻译、罗马音和 Ruby 注音。
- **播放交互**：轻点歌词跳转到对应时间，拖动浏览，长按复制。iPad 支持指针悬停。

<details>
<summary>查看更多效果</summary>

| Ruby 注音 | 伴唱 |
| --- | --- |
| <img src="Documentation/images/ruby.png" width="220" alt="日文歌词的注音、翻译与罗马音"> | <img src="Documentation/images/background-vocals.png" width="220" alt="主歌词下方的伴唱"> |

</details>

## 安装

支持 iOS / iPadOS 18 及以上，需要 Swift 6.1 或更新的工具链。

在 Xcode 中打开 **File → Add Package Dependencies…**，输入主仓库地址 `https://github.com/kmgcc/melismakit.git`，版本规则选 Up to Next Minor Version，从 `0.5.0` 起。UIKit 项目添加 `MelismaKit`，SwiftUI 项目同时添加 `MelismaKitSwiftUI`。

## 快速接入

创建一个 `LyricsView`，把 TTML 数据和播放器的时间传给它。SwiftUI 中用 `MelismaKitViewRepresentable(view: lyrics)` 挂载这个视图。

```swift
import MelismaKit

let lyrics = LyricsView(frame: .zero)
try lyrics.load(ttml: ttmlData, time: playbackTime, playing: isPlaying)

// 播放或暂停时，同步播放器的当前位置。
lyrics.synchronize(time: playbackTime, playing: isPlaying)
```

播放器跳转后，调用 `synchronize(time:playing:seek:)` 并传入 `seek: true`。用户点按歌词时，通过 `onSeek` 取到目标时间，再交给播放器。[完整接入示例](Documentation/INTEGRATION.md)

## 调整样式

用 `LyricsConfiguration` 调整焦点行的位置、滚动的时长和回弹，以及字体、颜色和翻译字号。例如下面这组参数把焦点行放在视图偏上方，并减少切行回弹。

```swift
var configuration = LyricsConfiguration()
configuration.fontSize = 34
configuration.alignPosition = 0.32
configuration.springDuration = 0.5
configuration.springBounce = 0.4
lyrics.configuration = configuration
```

[配置参考](Documentation/CONFIGURATION.md) | [完整文档](Documentation/README.md) | [变更记录](CHANGELOG.md)

## 许可证

[AGPL 3.0](LICENSE) | [第三方归属](NOTICE)
