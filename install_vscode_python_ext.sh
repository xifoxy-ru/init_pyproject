#!/usr/bin/env bash

set -euo pipefail

echo "VSCode Python 확장 설치를 시작합니다."

if ! command -v code >/dev/null 2>&1; then
    echo "code 명령어를 찾을 수 없습니다."
    echo ""
    echo "VSCode에서 아래 작업을 먼저 실행하세요."
    echo "Cmd + Shift + P"
    echo "Shell Command: Install 'code' command in PATH"
    echo ""
    exit 1
fi

extensions=(
    "ms-python.python"
    "ms-python.vscode-pylance"
    "ms-python.debugpy"
    "ms-python.pylint"
    "ms-python.black-formatter"
    "ms-python.isort"
    "charliermarsh.ruff"
    "njpwerner.autodocstring"
    "streetsidesoftware.code-spell-checker"
)

for extension in "${extensions[@]}"; do
    echo "Installing: ${extension}"
    code --install-extension "${extension}" --force
done

echo ""
echo "VSCode Python 확장 설치 완료."
echo "설치된 확장 목록:"
code --list-extensions
