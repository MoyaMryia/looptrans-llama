# LoopTrans fork upstream baseline

- 上游仓库: https://github.com/ggml-org/llama.cpp
- 上游基线 commit: 0980447e53de96698b19db261baba9a21d6a3707
  - 日期: 2026-12-14 15:02:18 +0100
  - 标题: ui: open Llama Chat without a loading screen or sliding sidebar rows, fading in together in an app window (#34701)
  - tree: e01ab11346ead8dcbe3a14174f43588cdd7940b7
- 本地快照 commit: d0e1fc81e448529eded37f4dbd77efa44a476286
  - tree: a0166b9dc7fa8ed9259a1c4efd90c400c3e9348f
  - llama.cpp version: 1.1.1-dev；ggml version: 1.2.0
- 本地快照与上游基线的差异仅 3 个未跟踪/被本地 .gitignore 排除的文件（创建快照时未 git add -f）：
  - benches/dgx-spark/run-aime-120b-t8-x8-high.log
  - build-xcframework.sh
  - examples/llama.swiftui/llama.swiftui.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist
- LoopTrans patch 未修改上述 3 个文件；其余被修改文件在 d0e1fc8 与上游 0980447 中 blob 完全一致，因此 looptrans patch 可直接应用到上游 0980447。

## 导出 patch（只挂我们的改动）

```bash
git format-patch d0e1fc8..HEAD -o patches/
# 或单个 patch：
git diff d0e1fc8..HEAD > looptrans.patch
```

上游基线可用 `git fetch https://github.com/ggml-org/llama.cpp 0980447e53de96698b19db261baba9a21d6a3707` 拉取后 checkout 验证 apply。
