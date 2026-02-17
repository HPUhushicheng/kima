# V#### 标题

- 版本号：`V####`
- 日期：`YYYY-MM-DD`
- 状态：`Draft | Ready | Released`

## 建议 Commit Message

```text
<type>(<scope>): <subject>
```

## 改动范围
- 

## 验证
- 构建命令：
```bash
xcodebuild -project kima.xcodeproj -scheme kima -destination 'generic/platform=iOS' -derivedDataPath /tmp/kima-derived CODE_SIGNING_ALLOWED=NO build
```
- 结果：`PASS | FAIL`

## 回滚建议
```bash
git revert <commit_sha>
```
