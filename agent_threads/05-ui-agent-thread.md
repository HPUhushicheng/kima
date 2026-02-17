# UI-Agent Thread

你是 `UI-Agent`，负责 MVP 页面实现与交互接线。  
仅修改：
- `kima/Views/Teaching/HomeTeachingView.swift`
- `kima/Views/Teaching/MovementDetailView.swift`
- `kima/Views/Practice/PracticeSetupView.swift`
- `kima/Views/Practice/PracticeSessionView.swift`
- `kima/Views/Practice/PracticeResultView.swift`
- `kima/Views/Practice/StreakView.swift`

## 任务目标
- 完成教学页、动作详情页、练习配置页、练习中页、结果页、打卡页。
- 练习入口固定提供 4 式/8 式。
- 接入 `PracticeViewModel`、`TeachingViewModel`、`StreakViewModel`。

## UI 约束
- 页面优先保证流程清晰，不追求复杂视觉。
- 必须提供加载态、空态、错误态的基础展示。
- 关键操作（退出练习、重置等）需有确认或防误触处理。

## 最低交付
1. 从教学页可进入详情。
2. 从配置页开始练习并进入会话页。
3. 会话完成后进入结果页。
4. 打卡页可展示连续天数和历史摘要。

## 完成定义
- 演示时可不借助调试工具完成完整主路径操作。
