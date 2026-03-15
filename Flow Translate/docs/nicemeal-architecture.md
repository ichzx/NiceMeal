# NiceMeal Phase 1

## Goal

将旧的 `Flow Translate` 单 target 工程清理为 `NiceMeal` 的新骨架，并建立后续可扩展的 SwiftUI 结构。

## Module Shape

```text
App
DesignSystem
Domain
Data
Features
Shared
```

## Current Scope

- `Home` 作为第一优先 feature
- `History` 与 `Settings` 保留真实项目入口，但先用轻量实现
- `MealComposer` 作为主 CTA 的占位流程
- 数据先走 `InMemoryMealLogRepository`

## Design Direction

- 以 `Digest` 方案为首页视觉语言
- 保持内容优先
- 用系统控件承接 Apple 最新外观
- 食物可视化作为品牌记忆点，不让数据面板喧宾夺主
