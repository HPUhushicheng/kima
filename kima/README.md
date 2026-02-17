# TaijiDemo SwiftUI Skeleton

这个目录包含基于 MVP 清单搭建的 SwiftUI Demo 骨架，覆盖以下流程：

1. 教学列表查看动作。
2. 动作详情查看轨迹和步骤。
3. 选择 4 式/8 式并开始跟练。
4. 跟练中支持暂停、继续、退出。
5. 完成后进入结果页并记录打卡。
6. 打卡页查看连续天数与历史记录。

## 目录结构
- `TaijiDemoApp.swift`: 应用入口与环境对象注入。
- `Models/`: 动作模型、记录模型、计划枚举、结果模型。
- `Services/`: 动作数据源与本地记录存储。
- `ViewModels/`: 教学数据、练习状态机、打卡统计。
- `Views/`: 教学页、练习页、结果页和组件。
- `Resources/movements.json`: 动作数据示例。

## 接入现有工程
1. 把 `TaijiDemo` 目录内 Swift 文件拖入你的 Xcode 工程。
2. 把 `Resources/movements.json` 勾选到 App Target 的 Copy Bundle Resources。
3. 如果你已有 `@main App`，把 `RootTabView` 和对应的 `EnvironmentObject` 注入逻辑并入现有入口。
