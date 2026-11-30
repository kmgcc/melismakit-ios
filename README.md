# MelismaKit for iOS

> Apple Music 风格的原生逐字歌词组件，面向 iPhone 和 iPad。

把 TTML 歌词和当前播放时间交给 MelismaKit，即可在 SwiftUI 或 UIKit 中显示逐字高亮、弹簧滚动和对唱歌词。渲染使用 Core Text 与 Core Animation。组件从 macOS 版 MelismaKit 延伸而来，歌词动效基于 [AMLL](https://github.com/Steve-xmh/applemusic-like-lyrics) 实现。

[查看 macOS 版 MelismaKit](https://github.com/kmgcc/melismakit)

## 播放预览

<img src="Documentation/images/playback.gif" width="340" alt="iPhone 模拟器中的 MelismaKit 逐字高亮、弹簧滚动与对唱演示">

演示画面由 iPhone 模拟器上的 MelismaKit 渲染。歌词使用示例《Sunrise》，背景使用 AMLL 的网格渐变。

## 特性

- **歌词动画**：逐字扫亮、逐行高亮、弹簧滚动、非焦点行模糊、长音节辉光和间奏点。
- **多语言排版**：支持对唱、伴唱、翻译、罗马音和 Ruby 注音，使用 Core Text 排版拉丁文、中日韩文字与从右到左书写的文字。
- **触控交互**：轻点跳到对应时间，拖动浏览，长按复制歌词。iPad 支持指针悬停。
- **SwiftUI 与 UIKit**：提供 `LyricsView` 和 `MelismaKitViewRepresentable`，可配置字体、颜色、对齐、动效与刷新率。

| 逐字高亮 | Ruby 注音 |
| --- | --- |
| <img src="Documentation/images/word-highlight.png" width="240" alt="歌词逐字高亮与中文翻译"> | <img src="Documentation/images/ruby.png" width="240" alt="日文歌词的 Ruby 注音、翻译与罗马音"> |
| **伴唱** | **间奏点** |
| <img src="Documentation/images/background-vocals.png" width="240" alt="主歌词下方的伴唱"> | <img src="Documentation/images/interlude-dots.png" width="240" alt="演唱间隙中的三个间奏点"> |
| **对唱** | **长音节辉光** |
| <img src="Documentation/images/hero.png" width="240" alt="两个人声的歌词分别靠左和靠右"> | <img src="Documentation/images/glow.png" width="240" alt="长音节逐字扫亮时的辉光"> |

## 系统要求

- iOS / iPadOS 18 及以上
- Swift 6.1 或更高版本的兼容工具链（包使用 Swift 5 语言模式）
- `LyricsView` 是 `UIView`；SwiftUI 支持由 `MelismaKitSwiftUI` 产物提供
- ProMotion iPhone 需要宿主在 Info.plist 中设置 `CADisableMinimumFrameDurationOnPhone` 才能超过 60 Hz

### 与 macOS 版的渲染差异

iOS 的 Core Animation 不执行图层滤镜，渲染路径因此有三处不同：

- **模糊**：非焦点行在内容静止后烘焙成位图，播放中也一样；半径变化时异步重烘焙，并以 0.2 秒交叉淡入代替 macOS 的实时半径过渡。模糊用 vImage 三次盒式卷积逼近高斯，σ 与 macOS 的 `CIGaussianBlur` 一致。
- **辉光**：由字形轮廓投射的图层阴影绘制，按普通混合叠加；macOS 为加法混合。
- **行混合模式**：`blendMode` 与 `channelBlend` 的 plus-lighter / plus-darker 在 iOS 上按普通混合呈现。

## 安装

在 `Package.swift` 中添加依赖：

```swift
dependencies: [
    .package(url: "https://github.com/kmgcc/melismakit-ios.git", branch: "main")
]
```

在目标中链接所需产物：

```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "MelismaKit", package: "melismakit-ios"),
        .product(name: "MelismaKitSwiftUI", package: "melismakit-ios")
    ]
)
```

在 Xcode 中：**File → Add Package Dependencies…**，输入仓库地址，选择版本规则，然后勾选 `MelismaKit` 与 `MelismaKitSwiftUI`。只使用 UIKit 时，链接 `MelismaKit` 即可。

## 快速接入

### SwiftUI

`LyricsView` 是渲染与交互的唯一状态源。控制器或模型持有它，SwiftUI 的 `body` 只负责挂载。

```swift
import MelismaKit
import MelismaKitSwiftUI
import SwiftUI

@MainActor
final class LyricsController: ObservableObject {
    let view = LyricsView(frame: .zero)
    var onSeek: ((Double) -> Void)?

    init() {
        var configuration = LyricsConfiguration()
        configuration.fontSize = 32
        configuration.showTranslation = true
        view.configuration = configuration
        view.onSeek = { [weak self] mediaTime in
            self?.onSeek?(mediaTime)
        }
    }

    func load(_ ttml: Data, at mediaTime: Double, playing: Bool) throws {
        try view.load(ttml: ttml, time: mediaTime, playing: playing)
    }

    func update(mediaTime: Double, playing: Bool) {
        view.synchronize(time: mediaTime, playing: playing)
    }
}

struct LyricsPanel: View {
    @StateObject private var controller = LyricsController()
    let ttml: Data

    var body: some View {
        MelismaKitViewRepresentable(view: controller.view)
            .task { try? controller.load(ttml, at: 0, playing: false) }
    }
}
```

### UIKit

```swift
import MelismaKit
import UIKit

@MainActor
final class LyricsViewController: UIViewController {
    let lyrics = LyricsView(frame: .zero)

    override func loadView() {
        view = lyrics
    }

    func load(_ ttml: Data, at mediaTime: Double, playing: Bool) throws {
        try lyrics.load(ttml: ttml, time: mediaTime, playing: playing)
    }

    func update(mediaTime: Double, playing: Bool) {
        lyrics.synchronize(time: mediaTime, playing: playing)
    }
}
```

### 时钟契约

`load`、`install` 与 `synchronize` 接收的都是**媒体时间**，单位为秒。宿主直接传入当前播放位置；两次采样之间的插值由 `LyricsView` 完成：

- 在播放、暂停、Seek、切歌与恢复时调用 `synchronize(time:playing:)`。
- 周期性采样可以很稀疏；`LyricsView` 会依据 `hostTime` 在采样之间做有界预测。
- 用户拖动进度条时传入 `seek: true` 与 `motion: .immediate`，让图层栈直接定位。
- 点击歌词时，视图通过 `onSeek` 回传源媒体时间；宿主执行播放器 Seek。若点击需要级联动画，传入 `motion: .cascade`。

```swift
func seek(to mediaTime: Double) {
    player.seek(to: mediaTime)
    lyrics.synchronize(
        time: mediaTime,
        playing: player.isPlaying,
        seek: true,
        motion: .immediate
    )
}
```

### 加载与异步解析

`load(ttml:)` 会同步解码并安装文档，适合已经拿到数据的普通场景。较大的歌词或导入流程可以在主线程之外解析：

```swift
@MainActor
func loadInBackground(_ data: Data, into view: LyricsView) async throws {
    let document = try await TTMLDecoder().decodeAsync(data)
    view.install(document: document, time: 0, playing: false)
}
```

解码失败时，`TTMLDecoder` 抛出 `LyricsError.invalidTTML`。`load` 解析成功后才替换当前画面；解析失败时，上一份歌词继续显示。

## 配置

`LyricsConfiguration` 是完整的值类型配置。修改后赋给 `view.configuration` 即可，内部图层由视图维护。

```swift
var configuration = LyricsConfiguration()
configuration.fontWeight = 0.6
configuration.translationFontSize = 18
configuration.fontSize = 34
configuration.alignPosition = 0.32
configuration.springDuration = 0.55
configuration.springBounce = 0.75
configuration.showTranslation = true
configuration.showRuby = true
configuration.palette.mainActive = .white
configuration.palette.mainInactive = LyricsColor(0.52, 0.55, 0.60)
configuration.motion.pointerExitDelay = 0
configuration.fpsCap = 60
configuration.renderScale = 0.75
view.configuration = configuration
```

默认主歌词使用 SF Pro Bold，中文使用苹方。默认渲染配置下，翻译字号取主歌词设置字号的 55%。

位置弹簧优先使用 `springDuration` 与 `springBounce`；需要完全控制底层参数时再设置 `positionSpring`。

可用选项、默认值与常用组合见 [配置参考](Documentation/CONFIGURATION.md)。

## 生命周期与性能

- 每个可见歌词区域持有一个 `LyricsView`；同一区域只保留一套渲染状态。
- 视图隐藏、移出窗口或场景进入后台时，显示刷新自动暂停；回到前台时恢复。需要手动控制时，用 `automaticDisplayUpdates`，必要时调用 `prepareWakeEntryAnimation()`。
- 彻底移除视图前调用 `releaseRenderingResources()`。
- 长时间运行或进入后台时，可调用 `pruneTransientCaches()` 释放视口外的字形缓存。
- 全屏封面模糊、多层合成场景可以用 `setPointerInteractionSuppressed(_:)`，让浮层接管触控与指针事件。
- 可以降低 `renderScale`，或用 `fpsCap` 限制刷新率；先在真机上用 Instruments 测量，再决定取舍。

更完整的生命周期说明见 [接入指南](Documentation/INTEGRATION.md)，性能数据与测量方法见 [性能](Documentation/PERFORMANCE.md)。

## TTML 支持范围

内置解码器面向 AMLL 歌词 TTML：

- 默认按媒体绝对时间解释 `begin` / `end`；需要通用 W3C 父子相对时间时，显式使用 `TTMLDecoder(profile: .w3cRelative)`。
- 支持逐字 `span`、行级计时、对唱、伴唱、Ruby、翻译、罗马音、间奏标记与 `amll:meta` 元数据。
- 支持 iTunes / AMLL 扩展命名空间中的常用元数据字段。
- LRC、YRC、ASS 等格式可以先转换为 TTML，或自行构造 `LyricsDocument` 后调用 `install(document:)`。

## 测试

```sh
xcodebuild test -scheme MelismaKit-Package -destination 'platform=iOS Simulator,name=<设备名>'
```

设置 `TEST_RUNNER_MELISMA_PREVIEW_DIR=/某个目录` 后，渲染测试会把画面导出成 PNG，便于目视检查。可用 [演示素材生成脚本](script/showcase/make.sh) 在 iPhone 模拟器上重现上方动图。Demo、Probe、Bench 与 Parity 工具见 [macOS 版](https://github.com/kmgcc/melismakit)。

## 更新

Swift Package Manager：

```sh
swift package update MelismaKit
```

Xcode：**File → Packages → Update to Latest Package Versions**。

本仓库目前跟随 `main` 分支；首个标签发布后再改用版本规则。变更记录见 [CHANGELOG.md](CHANGELOG.md)。

## 架构与贡献

MelismaKit 的职责是歌词渲染。曲库、音频播放、歌词抓取、封面提取、主题持久化与应用设置由接入方负责。组件通过值类型、配置与媒体时间同宿主协作。

- 渲染管线与模块划分：[架构](Documentation/ARCHITECTURE.md)
- 构建、测试与基准：[测试指南](Documentation/TESTING.md)
- 参与开发：[CONTRIBUTING.md](CONTRIBUTING.md)

## 文档索引

| 文档 | 内容 |
|---|---|
| [接入指南](Documentation/INTEGRATION.md) | 生命周期、时钟、Seek、SwiftUI 边界与多 surface |
| [配置参考](Documentation/CONFIGURATION.md) | 全部配置项、默认值、枚举与常用组合 |
| [架构](Documentation/ARCHITECTURE.md) | 解码、计时、排版、图层与性能设计 |
| [性能](Documentation/PERFORMANCE.md) | macOS 版的参考测量与方法 |
| [测试指南](Documentation/TESTING.md) | 单元测试与视觉检查 |
| [贡献指南](CONTRIBUTING.md) | 开发环境、提交规范、PR 与发布流程 |
| [变更记录](CHANGELOG.md) | 版本历史 |
| [许可证](Documentation/LICENSING.md) | AGPL 3.0 与第三方归属 |
| [源码溯源](Documentation/PROVENANCE.md) | 派生、原创与待考条目 |

## 实现来源

MelismaKit 解析 AMLL 兼容的 TTML 子集；计时、布局、动效与交互的部分函数从 [AMLL (Apple Music-like Lyrics)](https://github.com/steve-xmh/applemusic-like-lyrics) 源码转写为 Swift，属于派生作品。派生涉及 AMLL 的 `packages/core` 与 `packages/ttml`，范围见 [NOTICE](NOTICE)，逐符号记录见 [源码溯源](Documentation/PROVENANCE.md)。

MelismaKit 是独立项目，AMLL 由其作者维护。

## 许可证

本项目以 GNU Affero 通用公共许可证第 3 版（AGPL 3.0）分发。完整条款见 [LICENSE](LICENSE)，第三方归属见 [NOTICE](NOTICE)。
