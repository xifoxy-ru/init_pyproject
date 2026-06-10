#!/usr/bin/env bash

set -euo pipefail

show_usage() {
    echo "Usage:"
    echo "  init_pyproject.sh <python-version> <project-dir>"
    echo ""
    echo "Examples:"
    echo "  init_pyproject.sh 3.11 ./my_project"
    echo "  init_pyproject.sh 3.12 ./prefix-suffix"
}

if [ "$#" -ne 2 ]; then
    show_usage
    exit 1
fi

PYTHON_VERSION="$1"
PROJECT_DIR="$2"

if [[ ! "$PYTHON_VERSION" =~ ^3\.[0-9]+$ ]]; then
    echo "Python version 형식이 올바르지 않습니다: ${PYTHON_VERSION}"
    echo "예: 3.10, 3.11, 3.12"
    exit 1
fi

if ! command -v uv >/dev/null 2>&1; then
    echo "uv 명령어를 찾을 수 없습니다."
    echo ""
    echo "먼저 uv를 설치하세요:"
    echo "  curl -LsSf https://astral.sh/uv/install.sh | sh"
    echo "  exec \$SHELL"
    echo "  uv --version"
    echo ""
    exit 1
fi

if ! command -v git >/dev/null 2>&1; then
    echo "git 명령어를 찾을 수 없습니다."
    echo "Git 설치 후 다시 실행하세요."
    exit 1
fi

PY_TARGET="py${PYTHON_VERSION/./}"

PROJECT_DIR="${PROJECT_DIR%/}"
PROJECT_NAME="$(basename "$PROJECT_DIR")"

PACKAGE_NAME="$(
    echo "$PROJECT_NAME" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/_/g' \
    | sed -E 's/^_+//; s/_+$//'
)"

if [ -z "$PACKAGE_NAME" ]; then
    echo "패키지 이름을 만들 수 없습니다."
    echo "프로젝트 이름을 영문/숫자 조합으로 지정하세요."
    exit 1
fi

echo "프로젝트 초기화를 시작합니다."
echo "Python target version : ${PYTHON_VERSION}"
echo "Tool target           : ${PY_TARGET}"
echo "Project directory     : ${PROJECT_DIR}"
echo "Project name          : ${PROJECT_NAME}"
echo "Package name          : ${PACKAGE_NAME}"
echo "Environment manager   : uv"
echo ""

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

if [ ! -d ".git" ]; then
    echo "Git repository를 초기화합니다."
    git init
else
    echo "Git repository가 이미 존재합니다. git init은 건너뜁니다."
fi

echo "uv Python ${PYTHON_VERSION} 설치/확인을 진행합니다."
uv python install "$PYTHON_VERSION"

echo ".python-version을 생성합니다."
uv python pin "$PYTHON_VERSION"

if [ ! -d ".venv" ]; then
    echo "uv로 .venv 가상환경을 생성합니다."
    uv venv --python "$PYTHON_VERSION" .venv
else
    echo ".venv가 이미 존재합니다. 생성은 건너뜁니다."
fi

VENV_PYTHON=".venv/bin/python"


echo "프로젝트 디렉토리 구조를 생성합니다."
mkdir -p ".vscode"
mkdir -p "src/${PACKAGE_NAME}"
mkdir -p "tests"
mkdir -p "scripts"

touch "src/${PACKAGE_NAME}/__init__.py"

if [ ! -f "src/${PACKAGE_NAME}/app.py" ]; then
    cat > "src/${PACKAGE_NAME}/app.py" <<'EOF'
def add(a: int, b: int) -> int:
    return a + b
EOF
fi

if [ ! -f "main.py" ]; then
    cat > "main.py" <<EOF
from ${PACKAGE_NAME}.app import add


def main() -> None:
    result = add(3, 5)
    print(result)


if __name__ == "__main__":
    main()
EOF
fi

if [ ! -f "tests/test_app.py" ]; then
    cat > "tests/test_app.py" <<EOF
from ${PACKAGE_NAME}.app import add


def test_add() -> None:
    assert add(2, 3) == 5
EOF
fi

if [ ! -f "input.txt" ]; then
    cat > "input.txt" <<'EOF'
123
EOF
fi

echo ".vscode/settings.json을 생성합니다."
cat > ".vscode/settings.json" <<'EOF'
{
  "python.defaultInterpreterPath": "${workspaceFolder}/.venv/bin/python",
  "python.terminal.activateEnvironment": true,

  "python.analysis.typeCheckingMode": "basic",
  "python.analysis.extraPaths": [
    "${workspaceFolder}/src"
  ],

  "editor.formatOnSave": true,
  "editor.defaultFormatter": "ms-python.black-formatter",

  "[python]": {
    "editor.defaultFormatter": "ms-python.black-formatter",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.organizeImports": "explicit"
    }
  },

  "editor.codeActionsOnSave": {
    "source.organizeImports": "explicit"
  },

  "black-formatter.args": [
    "--line-length",
    "88"
  ],

  "isort.args": [
    "--profile",
    "black"
  ],

  "pylint.enabled": true,
  "pylint.args": [
    "--max-line-length=88"
  ],

  "ruff.configuration": "${workspaceFolder}/pyproject.toml",

  "python.testing.pytestEnabled": true,
  "python.testing.unittestEnabled": false,
  "python.testing.pytestArgs": [
    "tests"
  ],

  "files.exclude": {
    "**/__pycache__": true,
    "**/.pytest_cache": true,
    "**/.mypy_cache": true,
    "**/.ruff_cache": true
  }
}
EOF

echo ".vscode/launch.json을 생성합니다."
cat > ".vscode/launch.json" <<'EOF'
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Python: 현재 파일 실행",
      "type": "debugpy",
      "request": "launch",
      "program": "${file}",
      "console": "integratedTerminal",
      "env": {
        "PYTHONPATH": "${workspaceFolder}/src"
      }
    },
    {
      "name": "Python: main.py 실행",
      "type": "debugpy",
      "request": "launch",
      "program": "${workspaceFolder}/main.py",
      "console": "integratedTerminal",
      "env": {
        "PYTHONPATH": "${workspaceFolder}/src"
      }
    },
    {
      "name": "Python: main.py < input.txt",
      "type": "debugpy",
      "request": "launch",
      "program": "${workspaceFolder}/scripts/debug_stdin.py",
      "console": "integratedTerminal",
      "env": {
        "PYTHONPATH": "${workspaceFolder}/src"
      }
    }
  ]
}
EOF

echo ".vscode/tasks.json을 생성합니다."
cat > ".vscode/tasks.json" <<'EOF'
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "make build",
      "type": "shell",
      "command": "make",
      "args": [
        "build"
      ],
      "group": {
        "kind": "build",
        "isDefault": true
      },
      "problemMatcher": [],
      "presentation": {
        "reveal": "always",
        "panel": "shared",
        "clear": true
      }
    }
  ]
}
EOF

echo ".vscode/extensions.json을 생성합니다."
cat > ".vscode/extensions.json" <<'EOF'
{
  "recommendations": [
    "ms-python.python",
    "ms-python.vscode-pylance",
    "ms-python.debugpy",
    "ms-python.pylint",
    "ms-python.black-formatter",
    "ms-python.isort",
    "charliermarsh.ruff",
    "njpwerner.autodocstring",
    "streetsidesoftware.code-spell-checker"
  ]
}
EOF

echo "scripts/debug_stdin.py를 생성합니다."
cat > "scripts/debug_stdin.py" <<'EOF'
from pathlib import Path
import runpy
import sys


def main() -> None:
    input_path = Path("input.txt")

    if not input_path.exists():
        raise FileNotFoundError("input.txt 파일이 없습니다.")

    with input_path.open("r", encoding="utf-8") as file:
        sys.stdin = file
        runpy.run_path("main.py", run_name="__main__")


if __name__ == "__main__":
    main()
EOF

echo "scripts/update_hooks.py를 생성합니다."
cat > "scripts/update_hooks.py" <<'EOF'
from __future__ import annotations

import re
import subprocess
from pathlib import Path


CONFIG_PATH = Path(".pre-commit-config.yaml")

REPOS = {
    "https://github.com/psf/black": r"^\d+\.\d+\.\d+$",
    "https://github.com/pycqa/isort": r"^\d+\.\d+\.\d+$",
    "https://github.com/astral-sh/ruff-pre-commit": r"^v\d+\.\d+\.\d+$",
    "https://github.com/pre-commit/mirrors-mypy": r"^v\d+\.\d+\.\d+$",
}


def version_key(tag: str) -> tuple[int, ...]:
    normalized = tag.removeprefix("v")
    return tuple(int(part) for part in normalized.split("."))


def list_tags(repo_url: str) -> list[str]:
    result = subprocess.run(
        ["git", "ls-remote", "--tags", repo_url],
        check=True,
        capture_output=True,
        text=True,
    )

    tags: list[str] = []

    for line in result.stdout.splitlines():
        ref = line.split()[-1]
        tag = ref.removeprefix("refs/tags/")

        if "^{}" in tag:
            continue

        tags.append(tag)

    return tags


def latest_stable_tag(repo_url: str, pattern: str) -> str:
    regex = re.compile(pattern)
    tags = [tag for tag in list_tags(repo_url) if regex.match(tag)]

    if not tags:
        raise RuntimeError(f"stable tag를 찾지 못했습니다: {repo_url}")

    return sorted(tags, key=version_key)[-1]


def update_config() -> None:
    content = CONFIG_PATH.read_text(encoding="utf-8")
    lines = content.splitlines()

    current_repo: str | None = None
    updated_lines: list[str] = []

    latest_by_repo = {
        repo: latest_stable_tag(repo, pattern)
        for repo, pattern in REPOS.items()
    }

    for line in lines:
        stripped = line.strip()

        if stripped.startswith("- repo: "):
            current_repo = stripped.removeprefix("- repo: ").strip()
            updated_lines.append(line)
            continue

        if stripped.startswith("rev: ") and current_repo in latest_by_repo:
            indent = line[: len(line) - len(line.lstrip())]
            updated_lines.append(f"{indent}rev: {latest_by_repo[current_repo]}")
            continue

        updated_lines.append(line)

    CONFIG_PATH.write_text("\n".join(updated_lines) + "\n", encoding="utf-8")

    for repo, tag in latest_by_repo.items():
        print(f"{repo} -> {tag}")


def main() -> None:
    if not CONFIG_PATH.exists():
        raise FileNotFoundError(".pre-commit-config.yaml 파일이 없습니다.")

    update_config()


if __name__ == "__main__":
    main()
EOF

echo "scripts/update_hooks.sh를 생성합니다."
cat > "scripts/update_hooks.sh" <<'EOF'
#!/usr/bin/env bash

set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "현재 디렉토리는 Git repository가 아닙니다."
    echo "먼저 git init을 실행하세요."
    exit 1
fi

.venv/bin/python scripts/update_hooks.py
.venv/bin/pre-commit run --all-files
EOF

chmod +x "scripts/update_hooks.sh"

echo "pyproject.toml을 생성합니다."
cat > "pyproject.toml" <<EOF
[project]
name = "${PACKAGE_NAME}"
version = "0.1.0"
description = "Python project initialized with uv."
readme = "README.md"
requires-python = ">=${PYTHON_VERSION}"
dependencies = []

[dependency-groups]
dev = [
    "black",
    "coverage",
    "isort",
    "mypy",
    "pre-commit",
    "pylint",
    "pytest",
    "ruff",
]

[tool.black]
line-length = 88
target-version = ["${PY_TARGET}"]

[tool.isort]
profile = "black"
line_length = 88

[tool.ruff]
line-length = 88
target-version = "${PY_TARGET}"

[tool.ruff.lint]
select = ["E", "F", "W", "I", "B"]
ignore = []

[tool.pylint.main]
disable = [
    "missing-module-docstring",
    "missing-function-docstring",
    "missing-class-docstring",
    "too-few-public-methods"
]

[tool.pylint.format]
max-line-length = 88

[tool.mypy]
python_version = "${PYTHON_VERSION}"
mypy_path = "src"
explicit_package_bases = true
strict = false
ignore_missing_imports = true
warn_unused_ignores = true
warn_return_any = true
warn_unused_configs = true

[tool.pytest.ini_options]
testpaths = ["tests"]
pythonpath = ["src"]
addopts = "-v"

[tool.coverage.run]
source = ["src"]
branch = true

[tool.coverage.report]
show_missing = true
skip_covered = true
EOF

echo "uv dev 환경을 동기화합니다."
uv sync

echo "Makefile을 생성합니다."
cat > "Makefile" <<'EOF'
UV := uv
PYTHON := .venv/bin/python
BLACK := .venv/bin/black
ISORT := .venv/bin/isort
RUFF := .venv/bin/ruff
PYLINT := .venv/bin/pylint
PYTEST := .venv/bin/pytest
MYPY := .venv/bin/mypy
COVERAGE := .venv/bin/coverage

.PHONY: sync sync-prod run run-input test lint format type coverage check build update-hooks clean

sync:
	$(UV) sync

sync-prod:
	$(UV) sync --no-dev

run:
	PYTHONPATH=src $(PYTHON) main.py

run-input:
	PYTHONPATH=src $(PYTHON) main.py < input.txt

test:
	PYTHONPATH=src $(PYTEST)

lint:
	$(RUFF) check .
	$(PYLINT) src tests main.py scripts

format:
	$(BLACK) .
	$(ISORT) .

type:
	MYPYPATH=src $(MYPY) src main.py scripts

coverage:
	$(COVERAGE) run -m pytest
	$(COVERAGE) report -m

check:
	$(BLACK) --check .
	$(ISORT) --check-only .
	$(RUFF) check .
	$(PYLINT) src tests main.py scripts
	MYPYPATH=src $(MYPY) src main.py scripts
	PYTHONPATH=src $(PYTEST)

build:
	$(MAKE) format
	$(MAKE) check

update-hooks:
	./scripts/update_hooks.sh

clean:
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".mypy_cache" -exec rm -rf {} +
	find . -type d -name ".ruff_cache" -exec rm -rf {} +
	rm -rf htmlcov .coverage
EOF

echo "README.md를 생성합니다."
cat > "README.md" <<EOF
# ${PROJECT_NAME}

## Overview

This project was initialized with a uv-based Python project initializer.

## Python Version

\`\`\`text
${PYTHON_VERSION}
\`\`\`

## Dependency Model

Runtime dependencies are stored in:

\`\`\`toml
[project]
dependencies = []
\`\`\`

Development dependencies are stored in:

\`\`\`toml
[dependency-groups]
dev = [
    "black",
    "coverage",
    "isort",
    "mypy",
    "pre-commit",
    "pylint",
    "pytest",
    "ruff",
]
\`\`\`

Development setup:

\`\`\`bash
uv sync
\`\`\`

Production-style setup without development tools:

\`\`\`bash
uv sync --no-dev
\`\`\`

## Add Dependencies

Runtime dependency:

\`\`\`bash
uv add requests
\`\`\`

Development dependency:

\`\`\`bash
uv add --dev pytest
\`\`\`

## Run

\`\`\`bash
make run
\`\`\`

## Run with stdin input

\`\`\`bash
make run-input
\`\`\`

This command runs:

\`\`\`bash
python main.py < input.txt
\`\`\`

## Test

\`\`\`bash
make test
\`\`\`

## Format

\`\`\`bash
make format
\`\`\`

## Lint

\`\`\`bash
make lint
\`\`\`

## Type Check

\`\`\`bash
make type
\`\`\`

## Coverage

\`\`\`bash
make coverage
\`\`\`

## Full Check

\`\`\`bash
make check
\`\`\`

## Build

\`\`\`bash
make build
\`\`\`

In this Python project, \`build\` means:

\`\`\`text
format + check
\`\`\`

It is designed to work with the VSCode default build shortcut:

\`\`\`text
Cmd + Shift + B
\`\`\`

## Update pre-commit hooks

\`\`\`bash
make update-hooks
\`\`\`

This project uses a stable-tag update helper instead of blindly accepting prerelease tags.

## VSCode

Recommended workflow:

\`\`\`bash
code .
\`\`\`

VSCode settings include:

- .venv interpreter path
- Black format on save
- isort organize imports on save
- Pylance src import path
- debugpy launch configurations
- default build task: make build

EOF

echo ".env.example을 생성합니다."
cat > ".env.example" <<'EOF'
APP_ENV=development
DEBUG=true
EOF

echo ".pre-commit-config.yaml을 생성합니다."
cat > ".pre-commit-config.yaml" <<'EOF'
repos:
  - repo: https://github.com/psf/black
    rev: 24.10.0
    hooks:
      - id: black

  - repo: https://github.com/pycqa/isort
    rev: 5.13.2
    hooks:
      - id: isort

  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.8.4
    hooks:
      - id: ruff

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.14.1
    hooks:
      - id: mypy
EOF


echo "pre-commit Git hook을 설치합니다."
"$VENV_PYTHON" -m pre_commit install

echo ""
echo "초기 검사를 실행합니다."
"$VENV_PYTHON" -m black .
"$VENV_PYTHON" -m isort .
PYTHONPATH=src "$VENV_PYTHON" -m pytest

echo ""
echo "프로젝트 초기화 완료. Git repository도 초기화되었습니다."
echo ""
echo "다음 명령어로 이동하세요:"
echo "cd ${PROJECT_DIR}"
echo ""
echo "VSCode 열기:"
echo "code ."
echo ""
echo "자주 쓰는 명령어:"
echo "make sync"
echo "make sync-prod"
echo "make run"
echo "make run-input"
echo "make test"
echo "make format"
echo "make lint"
echo "make type"
echo "make coverage"
echo "make check"
echo "make build"
echo "make update-hooks"
