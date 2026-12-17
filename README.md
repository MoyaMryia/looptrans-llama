# LoopTrans llama.cpp patches

LoopTransV2 fork 的**纯 patch 仓库**：不包含 llama.cpp 源码，只包含相对上游基线的 patch 系列和说明。

## 配套模型（Hugging Face）

- 模型仓库：[MoyaMryia/LoopTransV2-Qwen3.5-2B-Distil-Qwen3.8-Flash-Next](https://huggingface.co/MoyaMryia/LoopTransV2-Qwen3.5-2B-Distil-Qwen3.8-Flash-Next)
  - GGUF 权重：`gguf/LoopTransV2-Qwen3.5-2B-bf16.gguf`（在模型仓库内）
  - 本 patch 仓库是与该模型配套的 llama.cpp `looptrans` 推理实现；模型卡 README 已回链到本仓库。

## 上游基线

- upstream: https://github.com/ggml-org/llama.cpp
- base commit: `0980447e53de96698b19db261baba9a21d6a3707`
  - `ui: open Llama Chat without a loading screen or sliding sidebar rows, fading in together in an app window (#34701)`
  - date: 2026-12-14 15:02:18 +0100
  - tree: `e01ab11346ead8dcbe3a14174f43588cdd7940b7`
  - llama.cpp `1.1.1-dev`, ggml `1.2.0`
- 当前 looptrans 分支：`985a5f4`（11 个提交，基于本地快照 `d0e1fc8`）

## 应用方式

### 方式 A：应用 patch 系列（推荐，保留 11 个提交）

```bash
git clone https://github.com/ggml-org/llama.cpp
cd llama.cpp
git checkout 0980447e53de96698b19db261baba9a21d6a3707
git am /path/to/looptrans-patches/patches/*.patch
```

或使用仓库里的 `apply.sh`：

```bash
./apply.sh /path/to/llama.cpp
```

### 方式 B：应用单个合并 patch

```bash
cd llama.cpp
git apply /path/to/looptrans-patches/looptrans.patch
```

## 包含的改动

- `0001` `looptrans: add LoopTransV2 (Qwen3.5 looped) arch draft with schedule expansion, V2 iter_embed/gates, and parity tooling`
- `0002` `looptrans: implement full V2 Plan-A dynamic halting runtime (soft/soft_st/hard_greedy/committed), per-token batch masks, server/CLI integration and parity harness`
- `0003` `looptrans: staged fast-skip, KV hotspot profiler and quantized-KV FA fix`
- `0004` `looptrans: ReplaySSM rollback, F16 RS A/B, and server hashed prefix cache`
- `0005` `looptrans: add GPU backend audit mode`
- `0006` `looptrans: record upstream llama.cpp baseline`
- `0007` `looptrans: record GPU profiling findings and rejected experiments`
- `0008` `looptrans: close GPU direction audit for Q8 prefill and CUDA fusion`
- `0009` 复用冻结行的 GDN 门值，压缩遍只为活跃行计算门值，每个逻辑槽仍独立推进卷积和 GDN 状态。
- `0010` 在 R/S 状态就位时直接读取缓存视图，跳过零行的清零、收集和复制。状态搬移、快照和 ReplaySSM 仍走原路径。
- `0011` 增加 `tools/looptrans/check_reuse.py`，对比两次 profiler 导出的 token、退出深度及序列 0 的逐位 FP32 logits。用法见应用补丁后的 `LOOPTRANS.md` 第 6.1 节。

已应用前 8 个补丁的源码仓库可以增量更新。

```bash
git am /path/to/looptrans-patches/patches/0009-*.patch /path/to/looptrans-patches/patches/001[01]-*.patch
```

### 复用改动的实测范围

以 `5392b3a` 为对照，使用 LoopTransV2-Qwen3.5-2B BF16 和 4 道已有评测题。每个后端各跑 8 对，交替执行顺序。单序列 `hard_greedy`，`-t 6 -c 2048 -n 33 --warmup 4 --granularity none`，每次计入 28 个 decode 步骤。下表为每步平均耗时，单位为毫秒。

| 后端 | 建图与分配，改动前 → 后 | 整步耗时，改动前 → 后 |
| --- | ---: | ---: |
| Core Ultra 9 285H CPU | 0.949 → 0.764 | 77.39 → 76.62 |
| Intel 核显 Vulkan | 3.034 → 2.530 | 72.07 → 73.20 |

两端每对的建图与分配耗时均下降。整步耗时在不同轮次有升有降，Vulkan 平均变慢 1.6%，尚未观察到稳定的端到端提速。另有 CPU 10 组、Vulkan 6 组输出对照，逐序列 token 和退出深度一致，序列 0 导出的 logits 逐位一致。

## 构建 / 自检（CPU + Vulkan 示例）

```bash
cmake -B build-cpu -DGGML_CUDA=OFF -DGGML_VULKAN=OFF -DLLAMA_BUILD_TESTS=ON -DLLAMA_BUILD_EXAMPLES=ON -DLLAMA_BUILD_SERVER=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build-cpu -j16 --target llama-cli llama-server llama-quantize llama-looptrans-prof
bash tools/looptrans/kv_hotspot_test.sh /path/to/model.gguf /tmp/kv_hotspot 0
python3 tools/looptrans/check_parity.py --gguf /path/to/model.gguf --dynamic-dir /path/to/dynamic-dir --cases canonical,committed,soft,soft_st,hard_greedy
```

GPU / CUDA 迁移审计与性能记录见 `UPSTREAM_BASE.md` 与源码内的 `LOOPTRANS.md`（patch 应用后出现）。
