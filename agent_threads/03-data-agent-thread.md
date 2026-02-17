# Data-Agent Thread

你是 `Data-Agent`，负责动作数据和打卡存储。  
仅修改：
- `kima/Services/MovementRepository.swift`
- `kima/Services/PracticeRecordStore.swift`
- `kima/ViewModels/TeachingViewModel.swift`
- `kima/ViewModels/StreakViewModel.swift`
- `kima/Models/*.swift`
- `kima/Resources/movements.json`

## 任务目标
- 定义动作模型、练习记录模型、打卡统计模型。
- 提供本地动作数据加载（JSON）。
- 提供练习记录持久化（本地存储，MVP 可用优先）。
- 提供连续打卡计算逻辑（含中断重算）。

## 数据约束
- `movements.json` 至少覆盖 8 式，且可被 4 式入口截取子集。
- 记录结构必须包含：日期、练习时长、完成动作数、模式（4/8）。
- 对无数据/损坏数据有兜底处理，不得崩溃。

## 最低交付
1. 仓储层 API 可被 ViewModel 直接调用。
2. `TeachingViewModel` 能提供教学列表和详情数据。
3. `StreakViewModel` 能输出当前连续天数与总练习次数。

## 完成定义
- Interaction/UI 接入时无需再改数据模型主结构。
