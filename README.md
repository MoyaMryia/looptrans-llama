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
- 当前 looptrans 分支：`5392b3a`（8 个提交，基于本地快照 `d0e1fc8`）

## 应用方式

### 方式 A：应用 patch 系列（推荐，保留 6 个提交）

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

## 构建 / 自检（CPU + Vulkan 示例）

```bash
cmake -B build-cpu -DGGML_CUDA=OFF -DGGML_VULKAN=OFF -DLLAMA_BUILD_TESTS=ON -DLLAMA_BUILD_EXAMPLES=ON -DLLAMA_BUILD_SERVER=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build-cpu -j16 --target llama-cli llama-server llama-quantize llama-looptrans-prof
bash tools/looptrans/kv_hotspot_test.sh /path/to/model.gguf /tmp/kv_hotspot 0
python3 tools/looptrans/check_parity.py --gguf /path/to/model.gguf --dynamic-dir /path/to/dynamic-dir --cases canonical,committed,soft,soft_st,hard_greedy
```

GPU / CUDA 迁移审计与性能记录见 `UPSTREAM_BASE.md` 与源码内的 `LOOPTRANS.md`（patch 应用后出现）。
