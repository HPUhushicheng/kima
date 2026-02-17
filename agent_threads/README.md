# TaiJi Demo Agent Threads

本目录用于创建 6 个并行协作线程。每个线程只处理自己的文件边界，避免冲突。

## 使用方式
1. 新建一个 thread。
2. 把对应 `agent_threads/*.md` 全文粘贴给该 thread。
3. 让该 thread 只在文档指定文件中工作。
4. 线程完成后，把结果回填到 `agent_threads/STATUS.md`。

## 路径映射（规划名 -> 当前工程）
- `TaijiDemo/TaijiDemoApp.swift` -> `kima/kimaApp.swift`
- `TaijiDemo/Views/...` -> `kima/Views/...`
- `TaijiDemo/ViewModels/...` -> `kima/ViewModels/...`
- `TaijiDemo/Services/...` -> `kima/Services/...`
- `TaijiDemo/Models/...` -> `kima/Models/...`
- `TaijiDemo/Resources/movements.json` -> `kima/Resources/movements.json`
- `TaijiDemo/README.md` -> `kima/README.md`

## 全局约束
- 主路径固定为：教学 -> 跟练 -> 结果。
- 练习入口固定为：4 式、8 式。
- MVP 以可演示为目标，优先保证流程完整与状态稳定。
- 如需跨文件边界改动，先在提交说明中标注 `Cross-Agent Change`。

## 执行顺序
1. `02-architecture-agent-thread.md`
2. `03-data-agent-thread.md`
3. `04-interaction-agent-thread.md`
4. `05-ui-agent-thread.md`
5. `06-qa-agent-thread.md`
