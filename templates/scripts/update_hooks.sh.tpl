#!/usr/bin/env bash

set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "현재 디렉토리는 Git repository가 아닙니다."
    echo "먼저 git init을 실행하세요."
    exit 1
fi

.venv/bin/python scripts/update_hooks.py
.venv/bin/pre-commit run --all-files
