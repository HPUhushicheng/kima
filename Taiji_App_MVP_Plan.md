# TaiJi Demo Agent 分工

## 目标
- 基于 MVP 清单，快速交付可演示的 SwiftUI 太极教学与跟练 Demo。
- 每个 Agent 负责单一领域，避免多人改同一模块造成冲突。

## Agent 列表
1. `Product-Agent`
- 负责：把控 MVP 范围、演示路径、文案一致性。
- 产出：需求边界、页面优先级、验收清单。

2. `Architecture-Agent`
- 负责：项目分层、导航结构、状态流设计。
- 产出：`Models/`、`ViewModels/`、`Services/` 基础骨架。

3. `UI-Agent`
- 负责：教学页、练习页、结果页、打卡页的 SwiftUI 页面实现。
- 产出：`Views/` 下页面与复用组件。

4. `Interaction-Agent`
- 负责：练习状态机、倒计时、暂停/继续、会话完成逻辑。
- 产出：`PracticeViewModel` 与跟练交互稳定性。

5. `Data-Agent`
- 负责：动作数据加载、本地打卡记录持久化、连续打卡计算。
- 产出：`MovementRepository`、`PracticeRecordStore`、`StreakViewModel`。

6. `QA-Agent`
- 负责：MVP 体验回归、边界场景检查、展示流程走查。
- 产出：演示检查项和发布前风险清单。

## 当前分配
1. `Product-Agent`
- 任务：锁定 4 式/8 式练习入口、定义“教学 -> 跟练 -> 结果”主路径。
- 文件：`Taiji_App_MVP_Plan.md`

2. `Architecture-Agent`
- 任务：搭建 SwiftUI 根入口、Tab + NavigationStack、环境对象注入。
- 文件：`TaijiDemo/TaijiDemoApp.swift`、`TaijiDemo/Views/RootTabView.swift`

3. `UI-Agent`
- 任务：完成教学页、动作详情页、练习配置页、练习中页、结果页、打卡页。
- 文件：`TaijiDemo/Views/Teaching/HomeTeachingView.swift`、`TaijiDemo/Views/Teaching/MovementDetailView.swift`、`TaijiDemo/Views/Practice/PracticeSetupView.swift`、`TaijiDemo/Views/Practice/PracticeSessionView.swift`、`TaijiDemo/Views/Practice/PracticeResultView.swift`、`TaijiDemo/Views/Practice/StreakView.swift`

4. `Interaction-Agent`
- 任务：实现练习状态机与倒计时推进逻辑，支持暂停、恢复、退出。
- 文件：`TaijiDemo/ViewModels/PracticeViewModel.swift`

5. `Data-Agent`
- 任务：动作数据源、练习记录持久化、打卡统计。
- 文件：`TaijiDemo/Services/MovementRepository.swift`、`TaijiDemo/Services/PracticeRecordStore.swift`、`TaijiDemo/ViewModels/TeachingViewModel.swift`、`TaijiDemo/ViewModels/StreakViewModel.swift`、`TaijiDemo/Models/*.swift`、`TaijiDemo/Resources/movements.json`

6. `QA-Agent`
- 任务：验证页面跳转和练习主流程完整性。
- 文件：`TaijiDemo/README.md`

## 执行顺序
1. `Architecture-Agent` 先搭骨架。
2. `Data-Agent` 提供可用数据和存储。
3. `Interaction-Agent` 完成练习流程核心。
4. `UI-Agent` 接入视图并补齐交互。
5. `QA-Agent` 做流程回归和展示检查。

## 协作原则
- 单个 Agent 只改自己负责文件；跨域改动通过 PR 说明并 @对应 Agent。
- 每个 Agent 提交时必须包含：改动摘要、可运行性说明、待确认风险。
- 以演示可用为第一目标，优先保证主路径顺畅，其次补充边界体验。
