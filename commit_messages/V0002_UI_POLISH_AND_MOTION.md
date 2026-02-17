# V0002 UI Polish And Motion

- 版本号：`V0002`
- 日期：`2026-02-17`
- 状态：`Ready`

## 建议 Commit Message

```text
feat(ui): polish taiji visual style and add guided session animations
```

## 改动范围
- 统一主题与页面背景：`kima/Views/Components/TaijiTheme.swift`
- 组件视觉升级：`kima/Views/Components/BreathBadge.swift`
- 导航与主页面样式：`kima/Views/RootTabView.swift`
- 教学页面重构：`kima/Views/Teaching/HomeTeachingView.swift`、`kima/Views/Teaching/MovementDetailView.swift`
- 练习页面重构：`kima/Views/Practice/PracticeSetupView.swift`、`kima/Views/Practice/PracticeSessionView.swift`、`kima/Views/Practice/PracticeResultView.swift`、`kima/Views/Practice/StreakView.swift`
- 练习状态增强：`kima/ViewModels/PracticeViewModel.swift`（增加动作进度与总进度计算）

## 验证
- 构建命令：
```bash
xcodebuild -project kima.xcodeproj -scheme kima -destination 'generic/platform=iOS' -derivedDataPath /tmp/kima-derived-v2 CODE_SIGNING_ALLOWED=NO build
```
- 结果：`BUILD SUCCEEDED`

## 回滚建议
```bash
git revert <commit_sha>
```
