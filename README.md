# MelismaKit for iOS — 已停止维护（Deprecated / End of Life）

> [!CAUTION]
> **停止维护公告**
>
> 本仓库（`kmgcc/melismakit-ios`）已正式**停止维护（End of Life）**，自公告发布起：
>
> - **不再发布**任何新功能、Bug 修复或安全更新；
> - **不再处理**新的 Issue、Pull Request 或兼容问题；
> - **不再推荐**在任何新项目或现有生产项目中继续依赖本仓库或其 `0.4.x` 版本。
>
> **请所有用户迁移至统一的官方主仓库：[kmgcc/melismakit](https://github.com/kmgcc/melismakit)。**

---

## 为什么停止维护？

`melismakit-ios` 曾是 MelismaKit 针对 iOS / iPadOS 的独立过渡分支，最后一次代码功能发布为 [`v0.4.0`](https://github.com/kmgcc/melismakit-ios/releases/tag/v0.4.0)。

自 `v0.5.0` 起，iOS 分支已完整合并回主仓库 [kmgcc/melismakit](https://github.com/kmgcc/melismakit)。如今主仓库已发布 `1.x` 正式版本（查看[最新正式发布](https://github.com/kmgcc/melismakit/releases/latest)），统一面向 **macOS 15+、iOS 18+ 与 iPadOS 18+**（工具链要求 **Swift 6.1+ / Xcode 16.3+**）进行长期维护与演进。

继续停留在 `melismakit-ios` 将无法获得后续的渲染架构升级、性能优化、问题修复以及多格式歌词解析、流动背景、播放控件和单画布舞台等能力。

---

## 如何迁移至统一主仓库

请将你的依赖从本仓库切换至 [kmgcc/melismakit](https://github.com/kmgcc/melismakit)：

| 变更项 | 旧仓库（已废弃） | 统一主仓库（推荐） |
| --- | --- | --- |
| Git 仓库地址 | `https://github.com/kmgcc/melismakit-ios.git` | `https://github.com/kmgcc/melismakit.git` |
| 推荐版本规则 | `0.4.x`（停止维护） | `from: "1.0.0"`（Up to Next Major Version） |
| 支持平台 | 仅 iOS 18+ | macOS 15+、iOS 18+、iPadOS 18+ |
| SwiftUI / UIKit 入口 | `MelismaKit` + `MelismaKitSwiftUI` | 统一包含在 `MelismaKit` 中（无独立 `MelismaKitSwiftUI` 产物） |

### Swift Package Manager 配置示例

```swift
dependencies: [
    .package(url: "https://github.com/kmgcc/melismakit.git", from: "1.0.0")
]
```

在目标中按需链接以下六个公开模块之一或多个：

| 模块 | 说明 |
| --- | --- |
| `MelismaKit` | 歌词计时、Core Text 排版、Metal 渲染与 SwiftUI / AppKit / UIKit 入口 |
| `MelismaModel` | 格式无关的歌词值模型、时间与元数据语义 |
| `MelismaFormats` | 8 种歌词格式的检测、解析、修复、清洗、合并与导出 |
| `MelismaBackground` | 封面驱动的流动背景与可复用 `BackdropRenderPass` |
| `MelismaControls` | 播放/暂停形变按钮、切歌动画与 `TransportControls` |
| `MelismaStage` | 背景与歌词共享 `CAMetalLayer` 的单画布舞台 |

完整的安装步骤、模块选择与 1.x 接入代码请查阅主仓库文档：

- [快速开始（简体中文）](https://github.com/kmgcc/melismakit/blob/main/Documentation/GETTING_STARTED.md)
- [Getting Started (English)](https://github.com/kmgcc/melismakit/blob/main/Documentation/GETTING_STARTED.en.md)
- [文档总览](https://github.com/kmgcc/melismakit/blob/main/Documentation/README.md)
- [主仓库 Releases](https://github.com/kmgcc/melismakit/releases)

---

## End-of-Life Notice (English)

> [!CAUTION]
> **This repository (`kmgcc/melismakit-ios`) is deprecated and no longer maintained.**
>
> No further features, bug fixes, security patches, or issue/PR support will be provided here. All iOS/iPadOS development was merged into the unified repository **[kmgcc/melismakit](https://github.com/kmgcc/melismakit)** starting with `v0.5.0`.
>
> Please migrate to `https://github.com/kmgcc/melismakit.git` (`from: "1.0.0"`), which supports **macOS 15+, iOS 18+, and iPadOS 18+** (Swift 6.1+ / Xcode 16.3+). Note that the standalone `MelismaKitSwiftUI` product has been consolidated into `MelismaKit`. See [Getting Started](https://github.com/kmgcc/melismakit/blob/main/Documentation/GETTING_STARTED.en.md) for current integration instructions.

---

## 历史存档与许可证

- 本仓库的最后一次代码发布为 [`v0.4.0`](https://github.com/kmgcc/melismakit-ios/tree/v0.4.0)，历史文档与变更记录仍可通过 [Documentation](Documentation/README.md) 与 [CHANGELOG.md](CHANGELOG.md) 查阅，仅供旧版本用户参考。
- 本仓库保留原开源许可证 **[AGPL-3.0-only](LICENSE)** 与第三方归属声明 **[NOTICE](NOTICE)**（含 [AMLL (Apple Music-like Lyrics)](https://github.com/amll-dev/applemusic-like-lyrics) 相关归属）。
