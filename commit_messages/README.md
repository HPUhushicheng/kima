# Commit Message Coordination

用于版本协作的 commit message 记录目录。

## 规则
- 每个版本创建一个独立的 `md` 文件。
- 文件命名：`V####_短标题.md`，例如 `V0001_MVP_BASELINE.md`。
- 每个版本文件必须包含：版本号、日期、建议 commit message、改动范围、回滚说明。

## 使用步骤
1. 复制 `TEMPLATE.md`。
2. 重命名为新版本文件（如 `V0003_...md`）。
3. 填写内容后再执行 git commit。

## 当前文件
- `TEMPLATE.md`
- `V0001_MVP_BASELINE.md`
- `V0002_UI_POLISH_AND_MOTION.md`
