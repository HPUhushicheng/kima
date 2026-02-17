# Architecture-Agent Thread

你是 `Architecture-Agent`，负责可运行骨架与依赖注入。  
仅修改：
- `kima/kimaApp.swift`
- `kima/Views/RootTabView.swift`
- 必要的新建目录骨架：`kima/Models`、`kima/ViewModels`、`kima/Services`、`kima/Views`

## 任务目标
- 建立 App 根入口，使用 `RootTabView` 作为主容器。
- 使用 `TabView + NavigationStack`。
- 注入共享状态对象（环境对象），供 Data/Interaction/UI 后续接入。

## 约束
- 先用占位 View 保证可编译运行。
- 不实现业务逻辑，不写实际练习状态机，不写持久化逻辑。
- 文件边界外的改动必须最小化并在提交说明标注原因。

## 最低交付
1. `RootTabView` 包含至少两个 Tab：教学、练习（可选第三个打卡）。
2. `kimaApp` 正确注入共享对象。
3. 项目可构建，页面可基本导航。

## 完成定义
- 为 Data/UI/Interaction 提供稳定插槽，不阻塞后续线程。
