# 变更记录

本项目的版本记录从 `0.2.0` 开始。格式参考 Keep a Changelog，版本号遵循语义化版本。

## [Unreleased]

## [0.4.0] - 2026-12-05

MelismaKit for iOS 的首个版本。本仓库从这里起成为 MelismaKit 的 iOS 专用分支，版本号独立于 macOS 版。

### 新增

- iOS / iPadOS 18 支持：`LyricsView` 是 `UIView`，`MelismaKitViewRepresentable` 是 `UIViewRepresentable`。
- 模糊行一律烘焙成位图，播放中也一样；半径变化时异步重烘焙，并以 0.2 秒交叉淡入。模糊用 vImage 三次盒式卷积逼近高斯，σ 与 `CIGaussianBlur` 一致。
- 重音辉光由字形轮廓投射的图层阴影绘制。
- 触控交互：轻点跳转、拖动浏览带减速、长按复制，iPad 指针悬停。
- 场景进入后台、视图隐藏或移出窗口时停止显示刷新。
- iOS 渲染测试与模糊精度测试；CI 改为在 iOS 模拟器上运行。
- `LyricsView.contextMenuItems`：宿主菜单元素追加在长按菜单末尾，自成一组，歌词列内任意位置都能打开。
- `LyricsView.copyLyricsMenuTitle`：设置内置“复制歌词”项的标题。
- 切换翻译、罗马音或 Ruby 时，各词从原位置沿重排弹簧移到新位置；新出现的字形淡入，移除的字形原地淡出。

### 变更

- 默认字体改为系统字体（SF Pro）与苹方，主歌词 Bold、翻译 Medium，翻译字号取主字号的 55%。字重设置不再选中 Condensed 等变宽字面。
- 罗马音音节与字逐个对齐：每个音节从自己那个字的左边起排，只在音节比字宽处拉开间距。换行只按歌词本身计算，开关罗马音保持原有换行。
- 逐行歌词的罗马音作为整行副行显示，位于翻译之上。

### 移除

- AppKit 代码路径与 macOS 平台支持。
- `MelismaKitDemo`、`MelismaKitProbe`、`MelismaKitBench`、`MelismaKitParity` 与 `script/`，它们继续在 macOS 版仓库中维护。
- `LyricsConfiguration.bakeSettledBlur`：iOS 没有实时滤镜路径，模糊总是烘焙。

### 修复

- `snapshotImage` 在设置了 `backdropColor` 时只导出背景色。
- `snapshotImage` 对已烘焙的行重复模糊。
- 罗马音在设置了时间偏移时错位到相邻词。
- 跨多个字、或中间带空格的词丢失部分音节。

### 变更（继承自 macOS 版）

- 位置弹簧优先使用 `springDuration` 与 `springBounce`，默认 `0.55` 与 `0.75`；`positionSpring` 保留为底层覆盖。

## [0.3.0] - 2026-11-02

这个版本把 MelismaKit 正式整理为独立的 macOS 歌词组件，并集中修复了增量安装与对唱间奏的行为。

### 新增

- 完整的接入、配置、架构、测试与贡献文档。
- `CHANGELOG.md`、Issue 模板与 PR 模板。
- 文档中明确区分展示时间偏移（`trackOffset`）与点击 Seek 偏移（`seekOffset`）。

### 变更

- 阶段性路线图、验证日志与行为踩坑记录已移出仓库；可复用的渲染契约并入架构文档，测试方法并入测试指南。
- 文档与示例使用 MelismaKit 的 API 与示例数据。
- README 的安装版本更新为 `0.3.0`。

### 修复

- 增量安装时保留已有歌词图层，切歌与重装过程保持连续画面。
- 对唱间奏标记与主行时间对齐。
- 行退场的高亮补齐在模糊返回前完成，最后一句保持亮度。
- 复用每个布局引擎的词分词器，减少进入重排时 NaturalLanguage 资源的重复初始化。

### 验证

- `swift build`（Debug/Release，warnings-as-errors）
- `swift test`
- `MelismaKitProbe` 真实规模冒烟
- `MelismaKitBench --verify-fixtures`
- `script/bench_gate.py`

## [0.2.2] - 2026-09-23

### 修复

- 将 parity 诊断从歌词渲染循环中移出，每帧路径只保留渲染工作。
- 减少播放期间模糊烘焙造成的卡顿。

## [0.2.1] - 2026-09-22

### 新增

- 静止行模糊烘焙：把静止行的模糊写入位图，render server 每帧直接复用。
- 离屏 bake/live 对照工具 `MelismaKitParity`。

### 性能

- 降低长时间播放时的合成开销，尤其是全屏与多行模糊场景。

## [0.2.0] - 2026-09-12

### 变更

- 包、产品与 target 正式更名为 `MelismaKit` / `MelismaKitSwiftUI`。
- 仓库从宿主项目中的实现抽取为独立 Swift Package，保留解码器、渲染器、测试、Demo 与 Probe。
- 增加独立构建、测试与基准入口。

### 新增

- `MelismaKitDemo` 的逐字、逐行、辉光、对唱/Ruby 与伴唱样本。
- `MelismaKitProbe` 确定性渲染与截图输出。
- 性能基准与合成 TTML 语料库。

### 文档

- 增加接入、许可证与源码溯源说明。
- 明确 AMLL 归属与 AGPL-3.0-only 分发方式。

[Unreleased]: https://github.com/kmgcc/melismakit-ios/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/kmgcc/melismakit-ios/releases/tag/v0.4.0
[0.3.0]: https://github.com/kmgcc/melismakit/releases/tag/v0.3.0
[0.2.2]: https://github.com/kmgcc/melismakit/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/kmgcc/melismakit/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/kmgcc/melismakit/tree/v0.2.0
