# 测试指南

MelismaKit for iOS 的测试分三层：解码与纯逻辑的 XCTest、渲染状态的行为回归，以及 iOS 渲染测试（烘焙模糊、阴影辉光、快照导出）。全部在 iOS 模拟器上运行。

## 1. 环境

- macOS 15 或更高版本，Xcode 26 或兼容的 Swift 6.1+ 工具链
- iOS 18 以上的模拟器

```sh
git clone https://github.com/kmgcc/melismakit-ios.git
cd melismakit-ios
swift package dump-package
```

这是纯 iOS 包，`swift build` 与 `swift test` 在 Mac 主机上不可用。

## 2. 常用命令

```sh
# 构建
xcodebuild build -scheme MelismaKit-Package -destination 'generic/platform=iOS Simulator'

# 全部测试
xcodebuild test -scheme MelismaKit-Package -destination 'platform=iOS Simulator,name=<设备名>'

# 只跑渲染测试，并把画面导出为 PNG
TEST_RUNNER_MELISMA_PREVIEW_DIR=/tmp/melisma-preview \
  xcodebuild test -scheme MelismaKit-Package -destination 'platform=iOS Simulator,name=<设备名>' \
  -only-testing:MelismaKitTests/IOSRenderingTests
```

CI 在模拟器上运行全部测试。

## 3. 测试分层

| 文件 | 覆盖 |
|---|---|
| `DecoderTests` | TTML 基础结构、媒体绝对时间、W3C 相对时间、元数据、Ruby、翻译、罗马音、对唱与伴唱 |
| `DecoderRobustnessTests` | 畸形 XML、命名空间、外部实体、异常时间属性、空白与边界输入 |
| `TimelineTests` | 播放集合、高亮集合、焦点、间奏、结尾、Seek 行为 |
| `TimingPolicyTests` | 提前量、相邻行切换、重叠、倒流、行尾补齐 |
| `LayoutTests` | 字体、度量、CJK/拉丁分块、Ruby/翻译布局、换行与重排 |
| `MotionTests` | 弹簧、重音包络、间奏采样、退场 |
| `BehaviorRegressionTests` | 模糊、点击级联、遮罩顺序、预测、伴唱展开、重音清理、退出补齐 |
| `IncrementalInstallationTests` | 切歌/重装时保留图层、增量布局与状态转换 |
| `SyntheticCorpusTests` | `Fixtures/` 语料库的字节级完整性与生成器一致性 |
| `BlurApproximationTests` | vImage 盒式卷积的 σ 与高斯一致 |
| `IOSRenderingTests` | 播放中烘焙模糊、阴影辉光、暂停后收敛、快照与屏幕像素一致 |

新增可观察行为时，至少补一个确定性单元测试；改渲染状态机时，优先在 `BehaviorRegressionTests` 或 `IncrementalInstallationTests` 中补回归。

## 4. 语料库

`Fixtures/` 是可复现的合成 TTML 语料库，覆盖：

- 行级计时与逐字计时；
- Ruby、翻译、罗马音；
- 对唱与间奏；
- CJK、Emoji、RTL 与组合字符；
- 长词压力。

`Fixtures/SHA256SUMS.txt` 记录字节哈希，`SyntheticCorpusTests` 会重新生成并比对。语料库需要更新时，把重新生成的结果与生成器变更一起提交。

`Fixtures/Showcase/` 下是渲染测试用的展示样本，与合成语料库分开维护。

## 5. 视觉检查

人工视觉确认仍是必要环节。改动排版、动效或合成后，用渲染测试导出的 PNG 或接入的应用，至少检查：

- 播放、暂停、Seek、切歌；
- 横竖屏切换、iPad 分屏与不同屏幕倍率；
- 轻点跳转、拖动浏览与减速、长按复制、iPad 指针悬停；
- 进入后台再回到前台；
- 长歌词、空歌词、仅含翻译/Ruby 的文档；
- 深色与浅色调色板；
- 低 `renderScale` 与 60 fps 上限下的清晰度/流畅度取舍。

提交视觉改动时，附上同一输入的前后截图或短视频。性能以真机 Instruments 为准，模拟器的帧耗时不代表真机。

## 6. 提交前检查

```sh
xcodebuild test -scheme MelismaKit-Package -destination 'platform=iOS Simulator,name=<设备名>'
git diff --check
```

## 7. 包测试的覆盖范围

组件测试覆盖解码、计时、布局与渲染；宿主特有的窗口、全屏、皮肤、主题映射、播放器时钟与资源生命周期由接入方在自己的工程中验证：

- 全屏播放页、迷你播放器与预览 surface；
- 播放器 Seek、切歌、暂停与恢复；
- 主题与封面颜色映射；
- 视图重设父容器与重新挂载；
- 应用重启后的恢复；
- 真实音频设备的时钟行为。

## 8. 添加测试

- 纯逻辑优先：解码、计时、布局与运动采样都应当可以脱离窗口测试。
- 时间相关的测试使用显式采样，时钟由测试用例提供。
- 渲染状态测试使用 `LyricsView.render(at:)` 或 `snapshotImage`，让测试脱离实际显示刷新。
- 测试夹具使用原创合成文本。
- 新测试文件加入 `Tests/MelismaKitTests/`，`Package.swift` 保持原样（测试 target 自动包含目录）。
