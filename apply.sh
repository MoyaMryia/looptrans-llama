#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 <path-to-llama.cpp-checkout>" >&2
  exit 2
fi

REPO_DIR="$1"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! git -C "$REPO_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "not a git checkout: $REPO_DIR" >&2
  exit 1
fi

BASE="0980447e53de96698b19db261baba9a21d6a3707"
CUR="$(git -C "$REPO_DIR" rev-parse HEAD 2>/dev/null || true)"
if [ "$CUR" != "$BASE" ]; then
  echo "warning: expected base $BASE, current HEAD is ${CUR:-none}; applying anyway" >&2
fi

git -C "$REPO_DIR" am "$HERE"/patches/*.patch
echo "applied LoopTrans patches to $REPO_DIR"
