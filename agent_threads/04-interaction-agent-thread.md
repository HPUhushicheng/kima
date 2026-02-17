# Interaction-Agent Thread

你是 `Interaction-Agent`，负责练习流程状态机和时间推进。  
仅修改：
- `kima/ViewModels/PracticeViewModel.swift`

## 任务目标
- 建立练习会话状态机：`idle -> preparing -> running -> paused -> finished/aborted`。
- 实现倒计时推进、动作切换、会话完成。
- 支持暂停、恢复、退出，并正确处理资源释放。

## 关键约束
- 状态切换必须可预测，禁止隐式跳转。
- 退出流程必须可重复触发且不崩溃。
- 倒计时在后台/前台切换时应有一致行为（MVP 允许简化，但要有策略）。

## 最低交付
1. 明确公开状态字段（供 UI 订阅）。
2. 公开控制方法：开始、暂停、恢复、结束、重置。
3. 提供结果摘要输出（时长、完成动作数、是否达标）。

## 完成定义
- UI 只需绑定状态即可驱动练习页，不需要再写流程判断。
